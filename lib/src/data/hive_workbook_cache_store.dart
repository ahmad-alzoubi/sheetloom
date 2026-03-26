import 'package:hive/hive.dart';

/// Default Hive box name for cached workbook manifests.
const String workbookManifestBoxName = 'workbook_manifest_box';

/// Default Hive box name for cached sheet payloads.
const String workbookSheetBoxName = 'workbook_sheet_box';

/// Default Hive box name for persisted workbook state.
const String workbookStateBoxName = 'workbook_state_box';

/// Default Hive box name for offline state waiting to be synchronized.
const String workbookStatePendingBoxName = 'workbook_state_pending_box';

/// Hive-backed cache store for workbook manifests, sheets, and user patches.
class HiveWorkbookCacheStore {
  /// Creates a cache store from already-opened Hive boxes.
  HiveWorkbookCacheStore({
    required this.manifestBox,
    required this.sheetBox,
    required this.stateBox,
    required this.pendingStateBox,
  });

  /// Box used for workbook manifest payloads.
  final Box<dynamic> manifestBox;

  /// Box used for sheet payloads.
  final Box<dynamic> sheetBox;

  /// Box used for the latest workbook state.
  final Box<dynamic> stateBox;

  /// Box used for state entries queued while offline.
  final Box<dynamic> pendingStateBox;

  /// Opens all default workbook cache boxes and returns a ready-to-use store.
  static Future<HiveWorkbookCacheStore> open({
    String manifestBoxNameOverride = workbookManifestBoxName,
    String sheetBoxNameOverride = workbookSheetBoxName,
    String stateBoxNameOverride = workbookStateBoxName,
    String pendingStateBoxNameOverride = workbookStatePendingBoxName,
  }) async {
    final manifestBox = await Hive.openBox<dynamic>(manifestBoxNameOverride);
    final sheetBox = await Hive.openBox<dynamic>(sheetBoxNameOverride);
    final stateBox = await Hive.openBox<dynamic>(stateBoxNameOverride);
    final pendingStateBox = await Hive.openBox<dynamic>(
      pendingStateBoxNameOverride,
    );

    return HiveWorkbookCacheStore(
      manifestBox: manifestBox,
      sheetBox: sheetBox,
      stateBox: stateBox,
      pendingStateBox: pendingStateBox,
    );
  }

  /// Reads a cached workbook manifest for a file, if present.
  Map<String, dynamic>? readManifest(int fileId) {
    return _readMap(manifestBox.get(fileId.toString()));
  }

  /// Writes a workbook manifest to cache.
  Future<void> writeManifest(int fileId, Map<String, dynamic> json) {
    return manifestBox.put(fileId.toString(), json);
  }

  /// Reads a cached sheet payload for a workbook version and user.
  Map<String, dynamic>? readSheet({
    required int fileId,
    required int version,
    required String userId,
    required String sheetId,
  }) {
    return _readMap(sheetBox.get(_sheetKey(fileId, version, userId, sheetId)));
  }

  /// Writes a sheet payload to cache.
  Future<void> writeSheet({
    required int fileId,
    required int version,
    required String userId,
    required String sheetId,
    required Map<String, dynamic> json,
  }) {
    return sheetBox.put(_sheetKey(fileId, version, userId, sheetId), json);
  }

  /// Reads the cached workbook state for a workbook version and user.
  Map<String, dynamic>? readState({
    required int fileId,
    required int version,
    required String userId,
  }) {
    return _readMap(stateBox.get(_stateKey(fileId, version, userId)));
  }

  /// Writes workbook state to cache.
  Future<void> writeState({
    required int fileId,
    required int version,
    required String userId,
    required Map<String, dynamic> json,
  }) {
    return stateBox.put(_stateKey(fileId, version, userId), json);
  }

  /// Adds a pending offline state entry, replacing any older entry for the key.
  Future<void> addPendingState({
    required int fileId,
    required String userId,
    required int version,
    required Map<String, dynamic> payload,
  }) async {
    await removePendingState(fileId: fileId, userId: userId, version: version);
    await pendingStateBox.add({
      'fileId': fileId,
      'userId': userId,
      'version': version,
      'payload': payload,
    });
  }

  /// Returns every pending state entry currently stored in Hive.
  List<PendingWorkbookStateEntry> pendingStateEntries() {
    final entries = <PendingWorkbookStateEntry>[];
    for (var index = 0; index < pendingStateBox.length; index++) {
      final key = pendingStateBox.keyAt(index);
      final raw = _readMap(pendingStateBox.get(key));
      if (raw == null) {
        continue;
      }

      entries.add(PendingWorkbookStateEntry(key: key, data: raw));
    }
    return entries;
  }

  /// Removes pending state entries for a workbook version and user.
  Future<void> removePendingState({
    required int fileId,
    required String userId,
    required int version,
  }) async {
    final keysToDelete = <dynamic>[];
    for (var index = 0; index < pendingStateBox.length; index++) {
      final key = pendingStateBox.keyAt(index);
      final entry = _readMap(pendingStateBox.get(key));
      if (entry == null) {
        continue;
      }

      if (entry['fileId'] == fileId &&
          entry['userId'] == userId &&
          entry['version'] == version) {
        keysToDelete.add(key);
      }
    }

    for (final key in keysToDelete) {
      await pendingStateBox.delete(key);
    }
  }

  /// Deletes a specific pending state entry by its Hive key.
  Future<void> deletePendingEntry(dynamic key) {
    return pendingStateBox.delete(key);
  }

  static Map<String, dynamic>? _readMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return Map<String, dynamic>.from(value);
    }
    if (value is Map) {
      return value.map((key, item) => MapEntry(key.toString(), item));
    }
    return null;
  }

  static String _sheetKey(
    int fileId,
    int version,
    String userId,
    String sheetId,
  ) {
    return '$fileId:$version:$userId:$sheetId';
  }

  static String _stateKey(int fileId, int version, String userId) {
    return '$fileId:$version:$userId';
  }
}

/// Value object describing a queued offline workbook state payload.
class PendingWorkbookStateEntry {
  /// Creates a pending workbook state entry.
  const PendingWorkbookStateEntry({required this.key, required this.data});

  /// Underlying Hive key for the pending record.
  final dynamic key;

  /// Stored JSON payload for the pending workbook state.
  final Map<String, dynamic> data;
}
