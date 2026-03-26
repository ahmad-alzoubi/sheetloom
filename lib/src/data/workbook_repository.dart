import '../models/workbook_model.dart';

typedef WorkbookConnectionChecker = Future<bool> Function();

abstract interface class WorkbookRepository {
  Future<WorkbookModel> loadManifest({
    required int fileId,
    bool forceRefresh = false,
  });

  Future<SheetModel> loadSheet({
    required int fileId,
    required int version,
    required String sheetId,
    required String userId,
    bool forceRefresh = false,
  });

  Future<WorkbookStateModel> loadState({
    required int fileId,
    required int version,
    required String userId,
    bool forceRefresh = false,
  });

  Future<WorkbookStateModel> saveState({
    required int fileId,
    required int version,
    required String userId,
    required List<WorkbookCellPatch> patches,
  });
}

abstract interface class WorkbookRemoteDataSource {
  Future<Map<String, dynamic>> fetchManifest({required int fileId});

  Future<Map<String, dynamic>> fetchSheet({
    required int fileId,
    required String sheetId,
    required String userId,
  });

  Future<Map<String, dynamic>> fetchState({
    required int fileId,
    required String userId,
  });

  Future<Map<String, dynamic>> saveState({
    required int fileId,
    required String userId,
    required Map<String, dynamic> payload,
  });
}
