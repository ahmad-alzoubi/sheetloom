import 'package:hive/hive.dart';

const String workbookManifestBoxName = 'workbook_manifest_box';
const String workbookSheetBoxName = 'workbook_sheet_box';
const String workbookStateBoxName = 'workbook_state_box';
const String workbookStatePendingBoxName = 'workbook_state_pending_box';

class HiveWorkbookCacheStore {
  HiveWorkbookCacheStore({
    required this.manifestBox,
    required this.sheetBox,
    required this.stateBox,
    required this.pendingStateBox,
  });

  final Box<dynamic> manifestBox;
  final Box<dynamic> sheetBox;
  final Box<dynamic> stateBox;
  final Box<dynamic> pendingStateBox;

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

  Map<String, dynamic>? readManifest(int fileId) {
    return _readMap(manifestBox.get(fileId.toString()));
  }

  Future<void> writeManifest(int fileId, Map<String, dynamic> json) {
    return manifestBox.put(fileId.toString(), json);
  }

  Map<String, dynamic>? readSheet({
    required int fileId,
    required int version,
    required String userId,
    required String sheetId,
  }) {
    return _readMap(sheetBox.get(_sheetKey(fileId, version, userId, sheetId)));
  }

  Future<void> writeSheet({
    required int fileId,
    required int version,
    required String userId,
    required String sheetId,
    required Map<String, dynamic> json,
  }) {
    return sheetBox.put(_sheetKey(fileId, version, userId, sheetId), json);
  }

  Map<String, dynamic>? readState({
    required int fileId,
    required int version,
    required String userId,
  }) {
    return _readMap(stateBox.get(_stateKey(fileId, version, userId)));
  }

  Future<void> writeState({
    required int fileId,
    required int version,
    required String userId,
    required Map<String, dynamic> json,
  }) {
    return stateBox.put(_stateKey(fileId, version, userId), json);
  }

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

class PendingWorkbookStateEntry {
  const PendingWorkbookStateEntry({required this.key, required this.data});

  final dynamic key;
  final Map<String, dynamic> data;
}
