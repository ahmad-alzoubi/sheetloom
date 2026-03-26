import 'package:flutter/foundation.dart';

@immutable
class WorkbookModel {
  const WorkbookModel({
    required this.schemaVersion,
    required this.workbookId,
    required this.fileId,
    required this.version,
    required this.displayName,
    required this.locale,
    required this.styles,
    required this.sheets,
  });

  final int schemaVersion;
  final String workbookId;
  final int fileId;
  final int version;
  final String displayName;
  final String locale;
  final List<CellStyleModel> styles;
  final List<SheetModel> sheets;

  factory WorkbookModel.fromJson(Map<String, dynamic> json) {
    return WorkbookModel(
      schemaVersion: _asInt(json['schemaVersion']) ?? 1,
      workbookId: json['workbookId']?.toString() ?? '',
      fileId: _asInt(json['fileId']) ?? 0,
      version: _asInt(json['version']) ?? 0,
      displayName: json['displayName']?.toString() ?? '',
      locale: json['locale']?.toString() ?? 'en',
      styles: _asList(json['styles'])
          .whereType<Map>()
          .map(
            (style) => CellStyleModel.fromJson(
              Map<String, dynamic>.from(style.cast<String, dynamic>()),
            ),
          )
          .toList(growable: false),
      sheets: _asList(json['sheets'])
          .whereType<Map>()
          .map(
            (sheet) => SheetModel.fromJson(
              Map<String, dynamic>.from(sheet.cast<String, dynamic>()),
            ),
          )
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'workbookId': workbookId,
      'fileId': fileId,
      'version': version,
      'displayName': displayName,
      'locale': locale,
      'styles': styles.map((style) => style.toJson()).toList(growable: false),
      'sheets': sheets.map((sheet) => sheet.toJson()).toList(growable: false),
    };
  }

  CellStyleModel? styleById(String? styleId) {
    if (styleId == null || styleId.isEmpty) {
      return null;
    }

    for (final style in styles) {
      if (style.id == styleId) {
        return style;
      }
    }
    return null;
  }

  SheetModel? sheetById(String sheetId) {
    for (final sheet in sheets) {
      if (sheet.id == sheetId) {
        return sheet;
      }
    }
    return null;
  }

  WorkbookModel copyWithSheet(SheetModel sheet) {
    return WorkbookModel(
      schemaVersion: schemaVersion,
      workbookId: workbookId,
      fileId: fileId,
      version: version,
      displayName: displayName,
      locale: locale,
      styles: styles,
      sheets: [
        for (final current in sheets) current.id == sheet.id ? sheet : current,
      ],
    );
  }
}

@immutable
class SheetModel {
  const SheetModel({
    required this.id,
    required this.name,
    required this.rows,
    required this.columns,
    required this.defaultRowHeight,
    required this.defaultColumnWidth,
    required this.mergedRanges,
    required this.rowDimensions,
    required this.columnDimensions,
    this.cells = const [],
  });

  final String id;
  final String name;
  final int rows;
  final int columns;
  final double defaultRowHeight;
  final double defaultColumnWidth;
  final List<MergedRangeModel> mergedRanges;
  final List<RowDimensionModel> rowDimensions;
  final List<ColumnDimensionModel> columnDimensions;
  final List<CellModel> cells;

  factory SheetModel.fromJson(Map<String, dynamic> json) {
    return SheetModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      rows: _asInt(json['rows']) ?? 0,
      columns: _asInt(json['columns']) ?? 0,
      defaultRowHeight: _asDouble(json['defaultRowHeight']) ?? 24,
      defaultColumnWidth: _asDouble(json['defaultColumnWidth']) ?? 96,
      mergedRanges: _asList(json['mergedRanges'])
          .whereType<Map>()
          .map(
            (range) => MergedRangeModel.fromJson(
              Map<String, dynamic>.from(range.cast<String, dynamic>()),
            ),
          )
          .toList(growable: false),
      rowDimensions: _asList(json['rowDimensions'])
          .whereType<Map>()
          .map(
            (dimension) => RowDimensionModel.fromJson(
              Map<String, dynamic>.from(dimension.cast<String, dynamic>()),
            ),
          )
          .toList(growable: false),
      columnDimensions: _asList(json['columnDimensions'])
          .whereType<Map>()
          .map(
            (dimension) => ColumnDimensionModel.fromJson(
              Map<String, dynamic>.from(dimension.cast<String, dynamic>()),
            ),
          )
          .toList(growable: false),
      cells: _asList(json['cells'])
          .whereType<Map>()
          .map(
            (cell) => CellModel.fromJson(
              Map<String, dynamic>.from(cell.cast<String, dynamic>()),
            ),
          )
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rows': rows,
      'columns': columns,
      'defaultRowHeight': defaultRowHeight,
      'defaultColumnWidth': defaultColumnWidth,
      'mergedRanges': mergedRanges.map((range) => range.toJson()).toList(),
      'rowDimensions': rowDimensions
          .map((dimension) => dimension.toJson())
          .toList(),
      'columnDimensions': columnDimensions
          .map((dimension) => dimension.toJson())
          .toList(),
      'cells': cells.map((cell) => cell.toJson()).toList(),
    };
  }

  CellModel? cellAt(int row, int col) {
    for (final cell in cells) {
      if (cell.row == row && cell.col == col) {
        return cell;
      }
    }
    return null;
  }

  MergedRangeModel? mergedRangeAt(int row, int col) {
    for (final range in mergedRanges) {
      if (range.contains(row, col)) {
        return range;
      }
    }
    return null;
  }

  double resolvedRowHeight(int row) {
    for (final dimension in rowDimensions) {
      if (dimension.row == row) {
        return dimension.hidden ? 0 : dimension.height;
      }
    }
    return defaultRowHeight;
  }

  double resolvedColumnWidth(int col) {
    for (final dimension in columnDimensions) {
      if (dimension.col == col) {
        return dimension.hidden ? 0 : dimension.width;
      }
    }
    return defaultColumnWidth;
  }
}

@immutable
class CellModel {
  const CellModel({
    required this.row,
    required this.col,
    required this.type,
    required this.rawValue,
    required this.displayValue,
    required this.formula,
    required this.isEditable,
    required this.styleId,
  });

  final int row;
  final int col;
  final String type;
  final dynamic rawValue;
  final String displayValue;
  final String? formula;
  final bool isEditable;
  final String? styleId;

  factory CellModel.fromJson(Map<String, dynamic> json) {
    return CellModel(
      row: _asInt(json['row']) ?? 0,
      col: _asInt(json['col']) ?? 0,
      type: json['type']?.toString() ?? 'blank',
      rawValue: json['rawValue'],
      displayValue: json['displayValue']?.toString() ?? '',
      formula: json['formula']?.toString(),
      isEditable: json['isEditable'] as bool? ?? false,
      styleId: json['styleId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'row': row,
      'col': col,
      'type': type,
      'rawValue': rawValue,
      'displayValue': displayValue,
      'formula': formula,
      'isEditable': isEditable,
      'styleId': styleId,
    };
  }

  CellModel copyWithPatch(dynamic nextRawValue) {
    final nextDisplayValue = switch (nextRawValue) {
      null => '',
      _ => nextRawValue.toString(),
    };

    return CellModel(
      row: row,
      col: col,
      type: type,
      rawValue: nextRawValue,
      displayValue: nextDisplayValue,
      formula: formula,
      isEditable: isEditable,
      styleId: styleId,
    );
  }
}

@immutable
class CellStyleModel {
  const CellStyleModel({
    required this.id,
    required this.fontSize,
    required this.fontWeight,
    required this.textColor,
    required this.backgroundColor,
    required this.horizontalAlign,
    required this.verticalAlign,
    required this.border,
    required this.textDirection,
    required this.numberFormat,
    required this.wrapText,
  });

  final String id;
  final double? fontSize;
  final int? fontWeight;
  final String? textColor;
  final String? backgroundColor;
  final String? horizontalAlign;
  final String? verticalAlign;
  final CellBorderModel border;
  final String? textDirection;
  final String? numberFormat;
  final bool wrapText;

  factory CellStyleModel.fromJson(Map<String, dynamic> json) {
    return CellStyleModel(
      id: json['id']?.toString() ?? '',
      fontSize: _asDouble(json['fontSize']),
      fontWeight: _asInt(json['fontWeight']),
      textColor: json['textColor']?.toString(),
      backgroundColor: json['backgroundColor']?.toString(),
      horizontalAlign: json['horizontalAlign']?.toString(),
      verticalAlign: json['verticalAlign']?.toString(),
      border: CellBorderModel.fromJson(
        _asMap(json['border']) ?? const <String, dynamic>{},
      ),
      textDirection: json['textDirection']?.toString(),
      numberFormat: json['numberFormat']?.toString(),
      wrapText: json['wrapText'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fontSize': fontSize,
      'fontWeight': fontWeight,
      'textColor': textColor,
      'backgroundColor': backgroundColor,
      'horizontalAlign': horizontalAlign,
      'verticalAlign': verticalAlign,
      'border': border.toJson(),
      'textDirection': textDirection,
      'numberFormat': numberFormat,
      'wrapText': wrapText,
    };
  }
}

@immutable
class CellBorderModel {
  const CellBorderModel({this.top, this.right, this.bottom, this.left});

  final CellBorderEdgeModel? top;
  final CellBorderEdgeModel? right;
  final CellBorderEdgeModel? bottom;
  final CellBorderEdgeModel? left;

  factory CellBorderModel.fromJson(Map<String, dynamic> json) {
    CellBorderEdgeModel? parseEdge(String key) {
      final value = _asMap(json[key]);
      if (value == null) {
        return null;
      }
      return CellBorderEdgeModel.fromJson(value);
    }

    return CellBorderModel(
      top: parseEdge('top'),
      right: parseEdge('right'),
      bottom: parseEdge('bottom'),
      left: parseEdge('left'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (top != null) 'top': top!.toJson(),
      if (right != null) 'right': right!.toJson(),
      if (bottom != null) 'bottom': bottom!.toJson(),
      if (left != null) 'left': left!.toJson(),
    };
  }
}

@immutable
class CellBorderEdgeModel {
  const CellBorderEdgeModel({
    required this.color,
    required this.width,
    required this.style,
  });

  final String? color;
  final double? width;
  final String? style;

  factory CellBorderEdgeModel.fromJson(Map<String, dynamic> json) {
    return CellBorderEdgeModel(
      color: json['color']?.toString(),
      width: _asDouble(json['width']),
      style: json['style']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'color': color, 'width': width, 'style': style};
  }
}

@immutable
class MergedRangeModel {
  const MergedRangeModel({
    required this.startRow,
    required this.startCol,
    required this.endRow,
    required this.endCol,
  });

  final int startRow;
  final int startCol;
  final int endRow;
  final int endCol;

  factory MergedRangeModel.fromJson(Map<String, dynamic> json) {
    return MergedRangeModel(
      startRow: _asInt(json['startRow']) ?? 0,
      startCol: _asInt(json['startCol']) ?? 0,
      endRow: _asInt(json['endRow']) ?? 0,
      endCol: _asInt(json['endCol']) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'startRow': startRow,
      'startCol': startCol,
      'endRow': endRow,
      'endCol': endCol,
    };
  }

  bool contains(int row, int col) {
    return row >= startRow && row <= endRow && col >= startCol && col <= endCol;
  }

  bool get isSingleCell => startRow == endRow && startCol == endCol;
}

@immutable
class RowDimensionModel {
  const RowDimensionModel({
    required this.row,
    required this.height,
    required this.hidden,
  });

  final int row;
  final double height;
  final bool hidden;

  factory RowDimensionModel.fromJson(Map<String, dynamic> json) {
    return RowDimensionModel(
      row: _asInt(json['row']) ?? 0,
      height: _asDouble(json['height']) ?? 24,
      hidden: json['hidden'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'row': row, 'height': height, 'hidden': hidden};
  }
}

@immutable
class ColumnDimensionModel {
  const ColumnDimensionModel({
    required this.col,
    required this.width,
    required this.hidden,
  });

  final int col;
  final double width;
  final bool hidden;

  factory ColumnDimensionModel.fromJson(Map<String, dynamic> json) {
    return ColumnDimensionModel(
      col: _asInt(json['col']) ?? 0,
      width: _asDouble(json['width']) ?? 96,
      hidden: json['hidden'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'col': col, 'width': width, 'hidden': hidden};
  }
}

@immutable
class WorkbookStateModel {
  const WorkbookStateModel({
    required this.fileId,
    required this.version,
    required this.patches,
    this.updatedAt,
  });

  final int fileId;
  final int version;
  final List<WorkbookCellPatch> patches;
  final String? updatedAt;

  factory WorkbookStateModel.fromJson(Map<String, dynamic> json) {
    return WorkbookStateModel(
      fileId: _asInt(json['fileId']) ?? 0,
      version: _asInt(json['version']) ?? 0,
      patches: _asList(json['patches'])
          .whereType<Map>()
          .map(
            (patch) => WorkbookCellPatch.fromJson(
              Map<String, dynamic>.from(patch.cast<String, dynamic>()),
            ),
          )
          .toList(growable: false),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileId': fileId,
      'version': version,
      'patches': patches.map((patch) => patch.toJson()).toList(growable: false),
      'updatedAt': updatedAt,
    };
  }
}

@immutable
class WorkbookCellPatch {
  const WorkbookCellPatch({
    required this.sheetId,
    required this.row,
    required this.col,
    required this.rawValue,
  });

  final String sheetId;
  final int row;
  final int col;
  final dynamic rawValue;

  factory WorkbookCellPatch.fromJson(Map<String, dynamic> json) {
    return WorkbookCellPatch(
      sheetId: json['sheetId']?.toString() ?? '',
      row: _asInt(json['row']) ?? 0,
      col: _asInt(json['col']) ?? 0,
      rawValue: json['rawValue'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'sheetId': sheetId, 'row': row, 'col': col, 'rawValue': rawValue};
  }

  String get key => '$sheetId:$row:$col';
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? _asDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return Map<String, dynamic>.from(value);
  }
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return null;
}

List<dynamic> _asList(dynamic value) {
  if (value is List) {
    return value;
  }
  return const [];
}
