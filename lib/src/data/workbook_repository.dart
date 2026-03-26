import '../models/workbook_model.dart';

/// Async callback used to report whether the app currently has network access.
typedef WorkbookConnectionChecker = Future<bool> Function();

/// Contract for loading workbook manifests, sheet payloads, and user state.
abstract interface class WorkbookRepository {
  /// Loads the workbook manifest for a file.
  ///
  /// The manifest usually contains workbook-level metadata, styles, and the
  /// list of available sheets.
  Future<WorkbookModel> loadManifest({
    required int fileId,
    bool forceRefresh = false,
  });

  /// Loads a single workbook sheet payload for the given user and version.
  Future<SheetModel> loadSheet({
    required int fileId,
    required int version,
    required String sheetId,
    required String userId,
    bool forceRefresh = false,
  });

  /// Loads the persisted workbook state for the given user.
  ///
  /// State is typically stored as sparse cell patches instead of full sheet
  /// snapshots.
  Future<WorkbookStateModel> loadState({
    required int fileId,
    required int version,
    required String userId,
    bool forceRefresh = false,
  });

  /// Saves the sparse workbook patches for the given user.
  Future<WorkbookStateModel> saveState({
    required int fileId,
    required int version,
    required String userId,
    required List<WorkbookCellPatch> patches,
  });
}

/// Contract for a remote source that fetches workbook data from a backend.
abstract interface class WorkbookRemoteDataSource {
  /// Fetches the workbook manifest from the backend.
  Future<Map<String, dynamic>> fetchManifest({required int fileId});

  /// Fetches a single sheet payload from the backend.
  Future<Map<String, dynamic>> fetchSheet({
    required int fileId,
    required String sheetId,
    required String userId,
  });

  /// Fetches the persisted workbook state from the backend.
  Future<Map<String, dynamic>> fetchState({
    required int fileId,
    required String userId,
  });

  /// Persists sparse workbook state to the backend.
  Future<Map<String, dynamic>> saveState({
    required int fileId,
    required String userId,
    required Map<String, dynamic> payload,
  });
}
