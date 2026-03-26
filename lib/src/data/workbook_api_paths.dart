/// Path configuration for the default workbook REST endpoints.
class WorkbookApiPaths {
  /// Creates a set of endpoint builders for workbook requests.
  const WorkbookApiPaths({
    this.manifestPathBuilder = _defaultManifestPath,
    this.sheetPathBuilder = _defaultSheetPath,
    this.statePathBuilder = _defaultStatePath,
    this.userIdQueryParameter = 'user_id',
  });

  /// Builds the manifest endpoint path for a file.
  final String Function(int fileId) manifestPathBuilder;

  /// Builds the sheet endpoint path for a file and sheet identifier.
  final String Function(int fileId, String sheetId) sheetPathBuilder;

  /// Builds the workbook state endpoint path for a file.
  final String Function(int fileId) statePathBuilder;

  /// Query parameter name used when sending the user identifier.
  final String userIdQueryParameter;

  /// Returns the manifest path for a file identifier.
  String manifestPath(int fileId) => manifestPathBuilder(fileId);

  /// Returns the sheet path for a file and sheet identifier.
  String sheetPath(int fileId, String sheetId) =>
      sheetPathBuilder(fileId, sheetId);

  /// Returns the workbook state path for a file identifier.
  String statePath(int fileId) => statePathBuilder(fileId);

  static String _defaultManifestPath(int fileId) =>
      '/api/files/$fileId/workbook-model';

  static String _defaultSheetPath(int fileId, String sheetId) =>
      '/api/files/$fileId/workbook-model/sheets/$sheetId';

  static String _defaultStatePath(int fileId) =>
      '/api/files/$fileId/workbook-state';
}
