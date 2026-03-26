class WorkbookApiPaths {
  const WorkbookApiPaths({
    this.manifestPathBuilder = _defaultManifestPath,
    this.sheetPathBuilder = _defaultSheetPath,
    this.statePathBuilder = _defaultStatePath,
    this.userIdQueryParameter = 'user_id',
  });

  final String Function(int fileId) manifestPathBuilder;
  final String Function(int fileId, String sheetId) sheetPathBuilder;
  final String Function(int fileId) statePathBuilder;
  final String userIdQueryParameter;

  String manifestPath(int fileId) => manifestPathBuilder(fileId);
  String sheetPath(int fileId, String sheetId) =>
      sheetPathBuilder(fileId, sheetId);
  String statePath(int fileId) => statePathBuilder(fileId);

  static String _defaultManifestPath(int fileId) =>
      '/api/files/$fileId/workbook-model';

  static String _defaultSheetPath(int fileId, String sheetId) =>
      '/api/files/$fileId/workbook-model/sheets/$sheetId';

  static String _defaultStatePath(int fileId) =>
      '/api/files/$fileId/workbook-state';
}
