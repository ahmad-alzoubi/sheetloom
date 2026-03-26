import 'dart:async';

import '../models/workbook_model.dart';
import 'hive_workbook_cache_store.dart';
import 'workbook_repository.dart';

/// Offline-first repository that combines a remote data source with local cache.
///
/// This repository mirrors the workflow commonly used in workbook-driven apps:
/// fetch manifests and sheets from a backend, cache them locally, allow sparse
/// edits while offline, and sync pending patches later.
class CachedWorkbookRepository implements WorkbookRepository {
  /// Creates a cached workbook repository.
  CachedWorkbookRepository({
    required this.remote,
    required this.isConnected,
    required this.cacheStore,
  });

  /// Remote source used for manifest, sheet, and state requests.
  final WorkbookRemoteDataSource remote;

  /// Callback used to determine whether network-backed requests can run.
  final WorkbookConnectionChecker isConnected;

  /// Local cache store used for manifests, sheets, and pending edits.
  final HiveWorkbookCacheStore cacheStore;

  @override
  /// Loads the workbook manifest, preferring cache when possible.
  Future<WorkbookModel> loadManifest({
    required int fileId,
    bool forceRefresh = false,
  }) async {
    final cached = cacheStore.readManifest(fileId);
    if (!forceRefresh && cached != null) {
      unawaited(_refreshManifest(fileId));
      return WorkbookModel.fromJson(cached);
    }

    final connected = await isConnected();
    if (connected || forceRefresh) {
      try {
        final json = await remote.fetchManifest(fileId: fileId);
        await cacheStore.writeManifest(fileId, json);
        return WorkbookModel.fromJson(json);
      } catch (_) {
        if (cached != null) {
          return WorkbookModel.fromJson(cached);
        }
        rethrow;
      }
    }

    if (cached != null) {
      return WorkbookModel.fromJson(cached);
    }

    throw Exception('Workbook manifest is unavailable offline.');
  }

  @override
  /// Loads a sheet payload, using local cache as an offline fallback.
  Future<SheetModel> loadSheet({
    required int fileId,
    required int version,
    required String sheetId,
    required String userId,
    bool forceRefresh = false,
  }) async {
    final cached = cacheStore.readSheet(
      fileId: fileId,
      version: version,
      userId: userId,
      sheetId: sheetId,
    );
    if (!forceRefresh && cached != null) {
      return SheetModel.fromJson(cached);
    }

    final connected = await isConnected();
    if (connected || forceRefresh) {
      try {
        final json = await remote.fetchSheet(
          fileId: fileId,
          sheetId: sheetId,
          userId: userId,
        );
        await cacheStore.writeSheet(
          fileId: fileId,
          version: version,
          userId: userId,
          sheetId: sheetId,
          json: json,
        );
        return SheetModel.fromJson(json);
      } catch (_) {
        if (cached != null) {
          return SheetModel.fromJson(cached);
        }
        rethrow;
      }
    }

    if (cached != null) {
      return SheetModel.fromJson(cached);
    }

    throw Exception('Workbook sheet is unavailable offline.');
  }

  @override
  /// Loads the persisted workbook state and opportunistically syncs pending data.
  Future<WorkbookStateModel> loadState({
    required int fileId,
    required int version,
    required String userId,
    bool forceRefresh = false,
  }) async {
    final cached = cacheStore.readState(
      fileId: fileId,
      version: version,
      userId: userId,
    );
    if (!forceRefresh && cached != null) {
      unawaited(syncPendingState(fileId: fileId, userId: userId));
      return WorkbookStateModel.fromJson(cached);
    }

    unawaited(syncPendingState(fileId: fileId, userId: userId));

    final connected = await isConnected();
    if (connected || forceRefresh) {
      try {
        final json = await remote.fetchState(fileId: fileId, userId: userId);
        await cacheStore.writeState(
          fileId: fileId,
          version: version,
          userId: userId,
          json: json,
        );
        return WorkbookStateModel.fromJson(json);
      } catch (_) {
        if (cached != null) {
          return WorkbookStateModel.fromJson(cached);
        }
      }
    }

    if (cached != null) {
      return WorkbookStateModel.fromJson(cached);
    }

    return WorkbookStateModel(
      fileId: fileId,
      version: version,
      patches: const [],
    );
  }

  @override
  /// Saves sparse workbook state locally first, then attempts remote sync.
  Future<WorkbookStateModel> saveState({
    required int fileId,
    required int version,
    required String userId,
    required List<WorkbookCellPatch> patches,
  }) async {
    final payload = {
      'version': version,
      'patches': patches.map((patch) => patch.toJson()).toList(growable: false),
    };
    final localState = WorkbookStateModel(
      fileId: fileId,
      version: version,
      patches: List<WorkbookCellPatch>.from(patches),
    );
    await cacheStore.writeState(
      fileId: fileId,
      version: version,
      userId: userId,
      json: localState.toJson(),
    );

    final connected = await isConnected();
    if (!connected) {
      await cacheStore.addPendingState(
        fileId: fileId,
        userId: userId,
        version: version,
        payload: payload,
      );
      return localState;
    }

    try {
      final json = await remote.saveState(
        fileId: fileId,
        userId: userId,
        payload: payload,
      );
      await cacheStore.writeState(
        fileId: fileId,
        version: version,
        userId: userId,
        json: json,
      );
      await cacheStore.removePendingState(
        fileId: fileId,
        userId: userId,
        version: version,
      );
      return WorkbookStateModel.fromJson(json);
    } catch (_) {
      await cacheStore.addPendingState(
        fileId: fileId,
        userId: userId,
        version: version,
        payload: payload,
      );
      return localState;
    }
  }

  /// Flushes pending offline state for a single workbook and user.
  Future<void> syncPendingState({
    required int fileId,
    required String userId,
  }) async {
    final connected = await isConnected();
    if (!connected) {
      return;
    }

    final entries = cacheStore.pendingStateEntries();
    for (final entry in entries) {
      final data = entry.data;
      if (data['fileId'] != fileId || data['userId'] != userId) {
        continue;
      }

      final version = data['version'];
      final payload = data['payload'];
      if (version is! int || payload is! Map) {
        await cacheStore.deletePendingEntry(entry.key);
        continue;
      }

      try {
        final json = await remote.saveState(
          fileId: fileId,
          userId: userId,
          payload: payload.cast<String, dynamic>(),
        );
        await cacheStore.writeState(
          fileId: fileId,
          version: version,
          userId: userId,
          json: json,
        );
        await cacheStore.deletePendingEntry(entry.key);
      } catch (_) {
        return;
      }
    }
  }

  Future<void> _refreshManifest(int fileId) async {
    final connected = await isConnected();
    if (!connected) {
      return;
    }

    try {
      final json = await remote.fetchManifest(fileId: fileId);
      await cacheStore.writeManifest(fileId, json);
    } catch (_) {}
  }
}
