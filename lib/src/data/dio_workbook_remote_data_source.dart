import 'package:dio/dio.dart';

import 'workbook_api_paths.dart';
import 'workbook_repository.dart';

/// Extracts a workbook payload map from a raw HTTP response body.
typedef WorkbookPayloadExtractor =
    Map<String, dynamic> Function(dynamic responseData);

/// `WorkbookRemoteDataSource` implementation backed by `dio`.
///
/// Use this when your backend exposes JSON endpoints for workbook manifests,
/// sheets, and workbook state.
class DioWorkbookRemoteDataSource implements WorkbookRemoteDataSource {
  /// Creates a Dio-backed workbook data source.
  DioWorkbookRemoteDataSource({
    required this.dio,
    this.paths = const WorkbookApiPaths(),
    this.payloadExtractor = _defaultPayloadExtractor,
  });

  /// HTTP client used to call workbook endpoints.
  final Dio dio;

  /// Path configuration used for all workbook API requests.
  final WorkbookApiPaths paths;

  /// Function used to normalize the backend response into a JSON payload map.
  final WorkbookPayloadExtractor payloadExtractor;

  @override
  /// Fetches the workbook manifest over HTTP.
  Future<Map<String, dynamic>> fetchManifest({required int fileId}) async {
    final response = await dio.get<dynamic>(paths.manifestPath(fileId));
    return payloadExtractor(response.data);
  }

  @override
  /// Fetches a single workbook sheet over HTTP.
  Future<Map<String, dynamic>> fetchSheet({
    required int fileId,
    required String sheetId,
    required String userId,
  }) async {
    final response = await dio.get<dynamic>(
      paths.sheetPath(fileId, sheetId),
      queryParameters: {paths.userIdQueryParameter: userId},
    );
    return payloadExtractor(response.data);
  }

  @override
  /// Fetches the persisted workbook state over HTTP.
  Future<Map<String, dynamic>> fetchState({
    required int fileId,
    required String userId,
  }) async {
    final response = await dio.get<dynamic>(
      paths.statePath(fileId),
      queryParameters: {paths.userIdQueryParameter: userId},
    );
    return payloadExtractor(response.data);
  }

  @override
  /// Saves sparse workbook state over HTTP.
  Future<Map<String, dynamic>> saveState({
    required int fileId,
    required String userId,
    required Map<String, dynamic> payload,
  }) async {
    final response = await dio.put<dynamic>(
      paths.statePath(fileId),
      queryParameters: {paths.userIdQueryParameter: userId},
      data: payload,
    );
    return payloadExtractor(response.data);
  }

  static Map<String, dynamic> _defaultPayloadExtractor(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      final data = responseData['data'];
      if (data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(data);
      }
      if (data is Map) {
        return data.map((key, value) => MapEntry(key.toString(), value));
      }
      return Map<String, dynamic>.from(responseData);
    }

    if (responseData is Map) {
      final normalized = responseData.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      final data = normalized['data'];
      if (data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(data);
      }
      if (data is Map) {
        return data.map((key, value) => MapEntry(key.toString(), value));
      }
      return normalized;
    }

    throw Exception('The workbook endpoint did not return a JSON object.');
  }
}
