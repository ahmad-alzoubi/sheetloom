import 'package:flutter/material.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../models/workbook_model.dart';

/// Scrollable spreadsheet viewport with pinned headers and merged cell support.
class SpreadsheetViewport extends StatefulWidget {
  /// Creates a spreadsheet viewport for a single sheet.
  const SpreadsheetViewport({
    super.key,
    required this.workbook,
    required this.sheet,
    required this.patchesByKey,
    required this.onEditCell,
  });

  /// Workbook manifest that provides shared styles.
  final WorkbookModel workbook;

  /// Sheet payload rendered by this viewport.
  final SheetModel sheet;

  /// Sparse patches keyed by `sheetId:row:col`.
  final Map<String, WorkbookCellPatch> patchesByKey;

  /// Callback triggered when an editable cell is tapped.
  final ValueChanged<CellModel> onEditCell;

  @override
  State<SpreadsheetViewport> createState() => _SpreadsheetViewportState();
}

class _SpreadsheetViewportState extends State<SpreadsheetViewport> {
  static const double _cornerColumnWidth = 72;
  static const double _headerRowHeight = 48;
  static const double _minimumDataRowHeight = 48;
  static const double _headerCellHorizontalPadding = 12;
  static const double _headerCellVerticalPadding = 8;
  static const double _dataCellHorizontalPadding = 12;
  static const double _dataCellVerticalPadding = 10;

  late final ScrollController _horizontalController;
  late final ScrollController _verticalController;

  @override
  void initState() {
    super.initState();
    _horizontalController = ScrollController();
    _verticalController = ScrollController();
  }

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mergedCellCache = <String, TableViewCell>{};

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Scrollbar(
          controller: _verticalController,
          thumbVisibility: true,
          child: Scrollbar(
            controller: _horizontalController,
            thumbVisibility: true,
            notificationPredicate: (notification) => notification.depth == 1,
            child: TableView.builder(
              pinnedRowCount: _pinnedRowCount,
              pinnedColumnCount: 1,
              rowCount: widget.sheet.rows + 1,
              columnCount: widget.sheet.columns + 1,
              horizontalDetails: ScrollableDetails.horizontal(
                controller: _horizontalController,
                physics: const ClampingScrollPhysics(),
              ),
              verticalDetails: ScrollableDetails.vertical(
                controller: _verticalController,
                physics: const ClampingScrollPhysics(),
              ),
              columnBuilder: (index) => TableSpan(
                extent: FixedTableSpanExtent(
                  index == 0
                      ? _cornerColumnWidth
                      : widget.sheet.resolvedColumnWidth(index),
                ),
              ),
              rowBuilder: (index) => TableSpan(
                extent: FixedTableSpanExtent(
                  index == 0 ? _headerRowHeight : _resolvedDataRowHeight(index),
                ),
              ),
              cellBuilder: (context, vicinity) {
                if (vicinity.row == 0 && vicinity.column == 0) {
                  return _buildHeaderCell(
                    context,
                    child: const Icon(Icons.table_rows_rounded, size: 18),
                  );
                }

                if (vicinity.row == 0) {
                  return _buildHeaderCell(
                    context,
                    child: Text(
                      _columnLabel(vicinity.column),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                }

                if (vicinity.column == 0) {
                  return _buildHeaderCell(
                    context,
                    child: Text(
                      '${vicinity.row}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  );
                }

                final merged = widget.sheet.mergedRangeAt(
                  vicinity.row,
                  vicinity.column,
                );
                if (merged != null && !merged.isSingleCell) {
                  final key = '${merged.startRow}:${merged.startCol}';
                  return mergedCellCache.putIfAbsent(
                    key,
                    () => _buildDataCell(
                      context,
                      row: merged.startRow,
                      col: merged.startCol,
                      mergedRange: merged,
                    ),
                  );
                }

                return _buildDataCell(
                  context,
                  row: vicinity.row,
                  col: vicinity.column,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  int get _pinnedRowCount {
    if (widget.sheet.rows <= 0 || widget.sheet.resolvedRowHeight(1) == 0) {
      return 1;
    }

    for (var col = 1; col <= widget.sheet.columns; col++) {
      if (_effectiveCell(1, col).displayValue.trim().isNotEmpty) {
        return 2;
      }
    }

    return 1;
  }

  TableViewCell _buildHeaderCell(
    BuildContext context, {
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return TableViewCell(
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(
          horizontal: _headerCellHorizontalPadding,
          vertical: _headerCellVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.7)),
        ),
        child: child,
      ),
    );
  }

  TableViewCell _buildDataCell(
    BuildContext context, {
    required int row,
    required int col,
    MergedRangeModel? mergedRange,
  }) {
    final cell = _effectiveCell(row, col);
    final style = widget.workbook.styleById(cell.styleId);
    final theme = Theme.of(context);
    final textDirection = _resolveTextDirection(
      style?.textDirection,
      cell.displayValue,
    );
    final border = _buildBorder(theme, style?.border);
    final isEditable = cell.isEditable;
    final child = Container(
      alignment: _alignmentFor(style),
      padding: const EdgeInsets.symmetric(
        horizontal: _dataCellHorizontalPadding,
        vertical: _dataCellVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: _parseColor(style?.backgroundColor) ?? theme.colorScheme.surface,
        border: border,
      ),
      child: Directionality(
        textDirection: textDirection,
        child: Text(
          cell.displayValue,
          textAlign: _textAlignFor(style),
          maxLines: style?.wrapText == true ? null : 1,
          overflow: style?.wrapText == true
              ? TextOverflow.visible
              : TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: style?.fontSize ?? 13,
            fontWeight: _fontWeight(style?.fontWeight),
            color: _parseColor(style?.textColor) ?? theme.colorScheme.onSurface,
          ),
        ),
      ),
    );

    return TableViewCell(
      rowMergeStart: mergedRange?.startRow,
      rowMergeSpan: mergedRange == null
          ? null
          : mergedRange.endRow - mergedRange.startRow + 1,
      columnMergeStart: mergedRange?.startCol,
      columnMergeSpan: mergedRange == null
          ? null
          : mergedRange.endCol - mergedRange.startCol + 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEditable ? () => widget.onEditCell(cell) : null,
          child: child,
        ),
      ),
    );
  }

  CellModel _effectiveCell(int row, int col) {
    final base =
        widget.sheet.cellAt(row, col) ??
        CellModel(
          row: row,
          col: col,
          type: 'blank',
          rawValue: null,
          displayValue: '',
          formula: null,
          isEditable: false,
          styleId: null,
        );
    final patch = widget.patchesByKey['${widget.sheet.id}:$row:$col'];
    if (patch == null) {
      return base;
    }
    return base.copyWithPatch(patch.rawValue);
  }

  Border _buildBorder(ThemeData theme, CellBorderModel? border) {
    BorderSide resolve(CellBorderEdgeModel? edge) {
      return BorderSide(
        color:
            _parseColor(edge?.color) ??
            theme.dividerColor.withValues(alpha: 0.75),
        width: edge?.width ?? 0.7,
      );
    }

    return Border(
      top: resolve(border?.top),
      right: resolve(border?.right),
      bottom: resolve(border?.bottom),
      left: resolve(border?.left),
    );
  }

  double _resolvedDataRowHeight(int row) {
    final height = widget.sheet.resolvedRowHeight(row);
    if (height <= 0) {
      return 0;
    }

    return height < _minimumDataRowHeight ? _minimumDataRowHeight : height;
  }

  AlignmentGeometry _alignmentFor(CellStyleModel? style) {
    final horizontal = style?.horizontalAlign?.toLowerCase();
    final vertical = style?.verticalAlign?.toLowerCase();

    final x = switch (horizontal) {
      'right' => 1.0,
      'center' => 0.0,
      _ => -1.0,
    };

    final y = switch (vertical) {
      'top' => -1.0,
      'middle' => 0.0,
      _ => 1.0,
    };

    return Alignment(x, y);
  }

  TextAlign _textAlignFor(CellStyleModel? style) {
    return switch (style?.horizontalAlign?.toLowerCase()) {
      'right' => TextAlign.right,
      'center' => TextAlign.center,
      'justify' => TextAlign.justify,
      _ => TextAlign.left,
    };
  }

  FontWeight _fontWeight(int? value) {
    if (value == null) {
      return FontWeight.w400;
    }
    if (value >= 700) {
      return FontWeight.w700;
    }
    if (value >= 600) {
      return FontWeight.w600;
    }
    if (value >= 500) {
      return FontWeight.w500;
    }
    return FontWeight.w400;
  }

  TextDirection _resolveTextDirection(String? styleDirection, String text) {
    final normalized = (styleDirection ?? '').trim().toLowerCase();
    if (normalized == 'rtl') {
      return TextDirection.rtl;
    }
    if (normalized == 'ltr') {
      return TextDirection.ltr;
    }

    return RegExp(r'[\u0600-\u06FF]').hasMatch(text)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  Color? _parseColor(String? value) {
    final raw = (value ?? '').trim().replaceFirst('#', '');
    if (raw.isEmpty) {
      return null;
    }

    final normalized = raw.length == 6 ? 'FF$raw' : raw;
    final colorValue = int.tryParse(normalized, radix: 16);
    if (colorValue == null) {
      return null;
    }
    return Color(colorValue);
  }

  String _columnLabel(int index) {
    var current = index;
    final buffer = StringBuffer();
    while (current > 0) {
      current -= 1;
      buffer.writeCharCode(65 + (current % 26));
      current ~/= 26;
    }
    return buffer.toString().split('').reversed.join();
  }
}
