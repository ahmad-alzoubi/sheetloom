import 'package:flutter/material.dart';

import '../data/workbook_repository.dart';
import '../models/workbook_model.dart';
import 'spreadsheet_viewport.dart';
import 'workbook_viewer_strings.dart';

/// Full-screen workbook experience with loading, sheet switching, and editing.
///
/// This widget wires together a [WorkbookRepository], the active user
/// identifier, and the built-in [SpreadsheetViewport] to offer a ready-to-use
/// workbook flow.
class WorkbookViewerScreen extends StatefulWidget {
  /// Creates a workbook viewer screen.
  const WorkbookViewerScreen({
    super.key,
    required this.fileId,
    required this.fileName,
    required this.userId,
    required this.repository,
    this.strings = const WorkbookViewerStrings(),
  });

  /// Numeric identifier of the file to load from the repository.
  final int fileId;

  /// Human-readable workbook title shown in the app bar.
  final String fileName;

  /// User identifier used for state and sheet requests.
  final String userId;

  /// Repository responsible for manifest, sheet, and state operations.
  final WorkbookRepository repository;

  /// Localizable strings and builders used by the screen.
  final WorkbookViewerStrings strings;

  @override
  State<WorkbookViewerScreen> createState() => _WorkbookViewerScreenState();
}

class _WorkbookViewerScreenState extends State<WorkbookViewerScreen> {
  WorkbookModel? _workbook;
  final Map<String, SheetModel> _loadedSheets = {};
  final Map<String, WorkbookCellPatch> _patches = {};
  bool _loading = true;
  bool _loadingSheet = false;
  bool _saving = false;
  String? _error;
  int _selectedSheetIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadWorkbook();
  }

  SheetModel? get _selectedSheet {
    final workbook = _workbook;
    if (workbook == null || workbook.sheets.isEmpty) {
      return null;
    }

    final index = _selectedSheetIndex.clamp(0, workbook.sheets.length - 1);
    final manifestSheet = workbook.sheets[index];
    return _loadedSheets[manifestSheet.id] ?? manifestSheet;
  }

  Future<void> _loadWorkbook({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final workbook = await widget.repository.loadManifest(
        fileId: widget.fileId,
        forceRefresh: forceRefresh,
      );
      final state = await widget.repository.loadState(
        fileId: widget.fileId,
        version: workbook.version,
        userId: widget.userId,
        forceRefresh: forceRefresh,
      );
      final firstSheetId = workbook.sheets.isEmpty
          ? null
          : workbook.sheets.first.id;
      final patches = <String, WorkbookCellPatch>{
        for (final patch in state.patches) patch.key: patch,
      };
      final loadedSheets = <String, SheetModel>{};
      if (firstSheetId != null) {
        final firstSheet = await widget.repository.loadSheet(
          fileId: widget.fileId,
          version: workbook.version,
          sheetId: firstSheetId,
          userId: widget.userId,
          forceRefresh: forceRefresh || patches.isNotEmpty,
        );
        loadedSheets[firstSheetId] = firstSheet;
      }

      if (!mounted) return;
      setState(() {
        _workbook = workbook;
        _loadedSheets
          ..clear()
          ..addAll(loadedSheets);
        _patches
          ..clear()
          ..addAll(patches);
        _selectedSheetIndex = 0;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _loadSheet(String sheetId) async {
    final workbook = _workbook;
    final shouldForceRefresh = _patches.isNotEmpty;
    if (workbook == null ||
        (_loadedSheets.containsKey(sheetId) && !shouldForceRefresh)) {
      return;
    }

    setState(() => _loadingSheet = true);
    try {
      final sheet = await widget.repository.loadSheet(
        fileId: widget.fileId,
        version: workbook.version,
        sheetId: sheetId,
        userId: widget.userId,
        forceRefresh: shouldForceRefresh,
      );
      if (!mounted) return;
      setState(() {
        _loadedSheets[sheetId] = sheet;
        _loadingSheet = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingSheet = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _selectSheet(int index) async {
    final workbook = _workbook;
    if (workbook == null || index == _selectedSheetIndex) {
      return;
    }

    setState(() {
      _selectedSheetIndex = index;
      _error = null;
    });
    await _loadSheet(workbook.sheets[index].id);
  }

  Future<void> _editCell(CellModel cell) async {
    final sheet = _selectedSheet;
    final workbook = _workbook;
    if (sheet == null || workbook == null || !cell.isEditable) {
      return;
    }

    final currentPatch = _patches['${sheet.id}:${cell.row}:${cell.col}'];
    final initialValue =
        currentPatch?.rawValue?.toString() ??
        cell.rawValue?.toString() ??
        cell.displayValue;
    final controller = TextEditingController(text: initialValue);
    final editContext = _resolveEditContext(sheet, cell);
    final result = await showDialog<String?>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: Text(editContext.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (editContext.contextLine case final contextLine?) ...[
                Text(
                  contextLine,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: controller,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: widget.strings.editValueFieldLabel,
                  border: const OutlineInputBorder(),
                ),
                minLines: 1,
                maxLines: 4,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text(widget.strings.cancelLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(''),
              child: Text(widget.strings.clearLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: Text(widget.strings.saveLabel),
            ),
          ],
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    final nextPatch = WorkbookCellPatch(
      sheetId: sheet.id,
      row: cell.row,
      col: cell.col,
      rawValue: result,
    );

    setState(() {
      _saving = true;
      _patches[nextPatch.key] = nextPatch;
    });

    try {
      final state = await widget.repository.saveState(
        fileId: widget.fileId,
        version: workbook.version,
        userId: widget.userId,
        patches: _patches.values.toList(growable: false),
      );
      SheetModel? refreshedSheet;
      try {
        refreshedSheet = await widget.repository.loadSheet(
          fileId: widget.fileId,
          version: workbook.version,
          sheetId: sheet.id,
          userId: widget.userId,
          forceRefresh: true,
        );
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _patches
          ..clear()
          ..addEntries(
            state.patches.map((patch) => MapEntry(patch.key, patch)),
          );
        if (refreshedSheet != null) {
          _loadedSheets[sheet.id] = refreshedSheet;
        }
        _saving = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  ({String title, String? contextLine}) _resolveEditContext(
    SheetModel sheet,
    CellModel cell,
  ) {
    final sectionLabel = _normalizedCellLabel(sheet.name);
    final fieldLabel = cell.row == 1
        ? null
        : _normalizedCellLabel(sheet.cellAt(1, cell.col)?.displayValue);
    final recordLabel = cell.col == 1
        ? null
        : _normalizedCellLabel(sheet.cellAt(cell.row, 1)?.displayValue);

    final title = switch ((fieldLabel, sectionLabel)) {
      (final String field?, _) => widget.strings.editFieldTitleBuilder(field),
      (_, final String section?) => widget.strings.editSectionTitleBuilder(
        section,
      ),
      _ => widget.strings.editCellTitleBuilder(
        _cellAddress(cell.col, cell.row),
      ),
    };

    final details = <String>[
      if (sectionLabel != null)
        widget.strings.sectionContextBuilder(sectionLabel),
      if (recordLabel != null && recordLabel != fieldLabel)
        widget.strings.recordContextBuilder(recordLabel),
    ];

    return (
      title: title,
      contextLine: details.isEmpty ? null : details.join(' • '),
    );
  }

  String? _normalizedCellLabel(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }

  String _cellAddress(int col, int row) {
    var current = col;
    final buffer = StringBuffer();
    while (current > 0) {
      current -= 1;
      buffer.writeCharCode(65 + (current % 26));
      current ~/= 26;
    }
    return '${buffer.toString().split('').reversed.join()}$row';
  }

  @override
  Widget build(BuildContext context) {
    final workbook = _workbook;
    final selectedSheet = _selectedSheet;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.fileName),
        actions: [
          IconButton(
            tooltip: widget.strings.refreshTooltip,
            onPressed: _loading
                ? null
                : () => _loadWorkbook(forceRefresh: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? _WorkbookErrorView(
                  message: _error!,
                  onRetry: _loadWorkbook,
                  retryLabel: widget.strings.retryLabel,
                )
              : workbook == null || workbook.sheets.isEmpty
              ? _WorkbookErrorView(
                  message: widget.strings.noSheetsMessage,
                  onRetry: _loadWorkbook,
                  retryLabel: widget.strings.retryLabel,
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workbook.displayName.isEmpty
                            ? widget.fileName
                            : workbook.displayName,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.strings.workbookSummaryBuilder(
                          workbook.version,
                          workbook.sheets.length,
                        ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (
                              var index = 0;
                              index < workbook.sheets.length;
                              index++
                            )
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: ChoiceChip(
                                  label: Text(workbook.sheets[index].name),
                                  selected: index == _selectedSheetIndex,
                                  onSelected: (_) => _selectSheet(index),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_saving || _loadingSheet)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _saving
                                    ? widget.strings.loadingChangesLabel
                                    : widget.strings.loadingSheetLabel,
                              ),
                            ],
                          ),
                        ),
                      Expanded(
                        child:
                            selectedSheet == null || selectedSheet.cells.isEmpty
                            ? Center(
                                child: Text(widget.strings.noSheetDataMessage),
                              )
                            : SpreadsheetViewport(
                                workbook: workbook,
                                sheet: selectedSheet,
                                patchesByKey: _patches,
                                onEditCell: _editCell,
                              ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _WorkbookErrorView extends StatelessWidget {
  const _WorkbookErrorView({
    required this.message,
    required this.onRetry,
    required this.retryLabel,
  });

  final String message;
  final Future<void> Function() onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 42),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}
