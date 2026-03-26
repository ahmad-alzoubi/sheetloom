import 'package:flutter/foundation.dart';

@immutable
/// Immutable workbook manifest used by the viewer and repositories.
class WorkbookModel {
  /// Creates a workbook manifest.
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

  /// Schema version used by the backend payload contract.
  final int schemaVersion;

  /// Stable workbook identifier from the backend.
  final String workbookId;

  /// File identifier that owns this workbook.
  final int fileId;

  /// Workbook version used for cache keys and state synchronization.
  final int version;

  /// Display name shown to end users.
  final String displayName;

  /// Locale associated with workbook content.
  final String locale;

  /// Shared style definitions referenced by cells.
  final List<CellStyleModel> styles;

  /// Manifest entries for every available sheet.
  final List<SheetModel> sheets;

  /// Builds a workbook manifest from JSON.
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

  /// Serializes this workbook manifest to JSON.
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

  /// Returns a style by identifier, or `null` when not found.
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

  /// Returns a sheet by identifier, or `null` when not found.
  SheetModel? sheetById(String sheetId) {
    for (final sheet in sheets) {
      if (sheet.id == sheetId) {
        return sheet;
      }
    }
    return null;
  }

  /// Returns a copy of the workbook manifest with one sheet replaced.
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
/// Immutable sheet payload containing dimensions, merges, and cells.
class SheetModel {
  /// Creates a sheet payload.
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

  /// Stable sheet identifier.
  final String id;

  /// Display name shown in the sheet picker.
  final String name;

  /// Total row count, excluding the synthetic header row shown by the UI.
  final int rows;

  /// Total column count, excluding the synthetic row-number column.
  final int columns;

  /// Default row height used when no override exists.
  final double defaultRowHeight;

  /// Default column width used when no override exists.
  final double defaultColumnWidth;

  /// List of merged cell regions for this sheet.
  final List<MergedRangeModel> mergedRanges;

  /// Per-row sizing and visibility overrides.
  final List<RowDimensionModel> rowDimensions;

  /// Per-column sizing and visibility overrides.
  final List<ColumnDimensionModel> columnDimensions;

  /// Materialized cell payloads for the sheet.
  final List<CellModel> cells;

  /// Builds a sheet payload from JSON.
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

  /// Serializes this sheet payload to JSON.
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

  /// Returns the cell at a given row and column, if present.
  CellModel? cellAt(int row, int col) {
    for (final cell in cells) {
      if (cell.row == row && cell.col == col) {
        return cell;
      }
    }
    return null;
  }

  /// Returns the merged range that contains a cell, if any.
  MergedRangeModel? mergedRangeAt(int row, int col) {
    for (final range in mergedRanges) {
      if (range.contains(row, col)) {
        return range;
      }
    }
    return null;
  }

  /// Resolves the effective row height after applying row overrides.
  double resolvedRowHeight(int row) {
    for (final dimension in rowDimensions) {
      if (dimension.row == row) {
        return dimension.hidden ? 0 : dimension.height;
      }
    }
    return defaultRowHeight;
  }

  /// Resolves the effective column width after applying column overrides.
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
/// Immutable cell payload used by the viewer.
class CellModel {
  /// Creates a cell payload.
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

  /// One-based row index.
  final int row;

  /// One-based column index.
  final int col;

  /// Backend-provided cell type.
  final String type;

  /// Raw cell value before formatting.
  final dynamic rawValue;

  /// Display text rendered by the viewer.
  final String displayValue;

  /// Original formula, if the backend exposes it.
  final String? formula;

  /// Whether the cell can be edited in the viewer.
  final bool isEditable;

  /// Identifier of the style definition used by this cell.
  final String? styleId;

  /// Builds a cell payload from JSON.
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

  /// Serializes this cell payload to JSON.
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

  /// Returns a copy of the cell with a replacement raw value and display text.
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
/// Shared style definition referenced by workbook cells.
class CellStyleModel {
  /// Creates a cell style definition.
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

  /// Unique style identifier used by cells.
  final String id;

  /// Font size used by the viewer, if provided.
  final double? fontSize;

  /// Numeric font weight, usually in CSS-like values such as 400 or 700.
  final int? fontWeight;

  /// Text color as a hex string.
  final String? textColor;

  /// Background color as a hex string.
  final String? backgroundColor;

  /// Horizontal alignment hint.
  final String? horizontalAlign;

  /// Vertical alignment hint.
  final String? verticalAlign;

  /// Border definition for the cell.
  final CellBorderModel border;

  /// Preferred text direction for rendered content.
  final String? textDirection;

  /// Number format hint from the backend, if exposed.
  final String? numberFormat;

  /// Whether the text should wrap instead of ellipsizing.
  final bool wrapText;

  /// Builds a cell style from JSON.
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

  /// Serializes this style definition to JSON.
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
/// Border definition for the four sides of a cell.
class CellBorderModel {
  /// Creates a border definition.
  const CellBorderModel({this.top, this.right, this.bottom, this.left});

  /// Top border edge.
  final CellBorderEdgeModel? top;

  /// Right border edge.
  final CellBorderEdgeModel? right;

  /// Bottom border edge.
  final CellBorderEdgeModel? bottom;

  /// Left border edge.
  final CellBorderEdgeModel? left;

  /// Builds a border definition from JSON.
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

  /// Serializes this border definition to JSON.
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
/// Single border edge definition for one side of a cell.
class CellBorderEdgeModel {
  /// Creates a border edge definition.
  const CellBorderEdgeModel({
    required this.color,
    required this.width,
    required this.style,
  });

  /// Edge color as a hex string.
  final String? color;

  /// Edge width in logical pixels.
  final double? width;

  /// Backend-provided border style descriptor.
  final String? style;

  /// Builds a border edge from JSON.
  factory CellBorderEdgeModel.fromJson(Map<String, dynamic> json) {
    return CellBorderEdgeModel(
      color: json['color']?.toString(),
      width: _asDouble(json['width']),
      style: json['style']?.toString(),
    );
  }

  /// Serializes this border edge to JSON.
  Map<String, dynamic> toJson() {
    return {'color': color, 'width': width, 'style': style};
  }
}

@immutable
/// Rectangular merge definition spanning one or more cells.
class MergedRangeModel {
  /// Creates a merged range.
  const MergedRangeModel({
    required this.startRow,
    required this.startCol,
    required this.endRow,
    required this.endCol,
  });

  /// First row in the merged range.
  final int startRow;

  /// First column in the merged range.
  final int startCol;

  /// Last row in the merged range.
  final int endRow;

  /// Last column in the merged range.
  final int endCol;

  /// Builds a merged range from JSON.
  factory MergedRangeModel.fromJson(Map<String, dynamic> json) {
    return MergedRangeModel(
      startRow: _asInt(json['startRow']) ?? 0,
      startCol: _asInt(json['startCol']) ?? 0,
      endRow: _asInt(json['endRow']) ?? 0,
      endCol: _asInt(json['endCol']) ?? 0,
    );
  }

  /// Serializes this merged range to JSON.
  Map<String, dynamic> toJson() {
    return {
      'startRow': startRow,
      'startCol': startCol,
      'endRow': endRow,
      'endCol': endCol,
    };
  }

  /// Returns whether the given cell position falls inside this range.
  bool contains(int row, int col) {
    return row >= startRow && row <= endRow && col >= startCol && col <= endCol;
  }

  /// Whether the range collapses to a single cell.
  bool get isSingleCell => startRow == endRow && startCol == endCol;
}

@immutable
/// Row-specific sizing and visibility override.
class RowDimensionModel {
  /// Creates a row dimension override.
  const RowDimensionModel({
    required this.row,
    required this.height,
    required this.hidden,
  });

  /// One-based row index.
  final int row;

  /// Effective row height.
  final double height;

  /// Whether the row is hidden.
  final bool hidden;

  /// Builds a row dimension override from JSON.
  factory RowDimensionModel.fromJson(Map<String, dynamic> json) {
    return RowDimensionModel(
      row: _asInt(json['row']) ?? 0,
      height: _asDouble(json['height']) ?? 24,
      hidden: json['hidden'] as bool? ?? false,
    );
  }

  /// Serializes this row dimension override to JSON.
  Map<String, dynamic> toJson() {
    return {'row': row, 'height': height, 'hidden': hidden};
  }
}

@immutable
/// Column-specific sizing and visibility override.
class ColumnDimensionModel {
  /// Creates a column dimension override.
  const ColumnDimensionModel({
    required this.col,
    required this.width,
    required this.hidden,
  });

  /// One-based column index.
  final int col;

  /// Effective column width.
  final double width;

  /// Whether the column is hidden.
  final bool hidden;

  /// Builds a column dimension override from JSON.
  factory ColumnDimensionModel.fromJson(Map<String, dynamic> json) {
    return ColumnDimensionModel(
      col: _asInt(json['col']) ?? 0,
      width: _asDouble(json['width']) ?? 96,
      hidden: json['hidden'] as bool? ?? false,
    );
  }

  /// Serializes this column dimension override to JSON.
  Map<String, dynamic> toJson() {
    return {'col': col, 'width': width, 'hidden': hidden};
  }
}

@immutable
/// Persisted workbook state for a user and workbook version.
class WorkbookStateModel {
  /// Creates a workbook state payload.
  const WorkbookStateModel({
    required this.fileId,
    required this.version,
    required this.patches,
    this.updatedAt,
  });

  /// File identifier that owns the workbook state.
  final int fileId;

  /// Workbook version this state belongs to.
  final int version;

  /// Sparse list of edited cells.
  final List<WorkbookCellPatch> patches;

  /// Optional backend-provided timestamp for the last update.
  final String? updatedAt;

  /// Builds workbook state from JSON.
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

  /// Serializes workbook state to JSON.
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
/// Sparse representation of a single edited cell.
class WorkbookCellPatch {
  /// Creates a workbook cell patch.
  const WorkbookCellPatch({
    required this.sheetId,
    required this.row,
    required this.col,
    required this.rawValue,
  });

  /// Identifier of the sheet that owns the cell.
  final String sheetId;

  /// One-based row index of the patched cell.
  final int row;

  /// One-based column index of the patched cell.
  final int col;

  /// Replacement raw value to persist.
  final dynamic rawValue;

  /// Builds a cell patch from JSON.
  factory WorkbookCellPatch.fromJson(Map<String, dynamic> json) {
    return WorkbookCellPatch(
      sheetId: json['sheetId']?.toString() ?? '',
      row: _asInt(json['row']) ?? 0,
      col: _asInt(json['col']) ?? 0,
      rawValue: json['rawValue'],
    );
  }

  /// Serializes this cell patch to JSON.
  Map<String, dynamic> toJson() {
    return {'sheetId': sheetId, 'row': row, 'col': col, 'rawValue': rawValue};
  }

  /// Stable map key in the form `sheetId:row:col`.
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
