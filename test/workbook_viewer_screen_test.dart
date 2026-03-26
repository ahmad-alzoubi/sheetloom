import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheetloom/sheetloom.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

void main() {
  testWidgets('loads workbook data, switches sheets, and saves patches', (
    tester,
  ) async {
    final repository = _FakeWorkbookRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: WorkbookViewerScreen(
          fileId: 9,
          fileName: 'Demo workbook',
          userId: 'user-1',
          repository: repository,
          strings: const WorkbookViewerStrings(
            refreshTooltip: 'Refresh workbook',
            retryLabel: 'Retry',
            loadingChangesLabel: 'Saving changes...',
            loadingSheetLabel: 'Loading sheet...',
            noSheetsMessage: 'No sheets available.',
            noSheetDataMessage: 'No data.',
            editValueFieldLabel: 'New value',
            cancelLabel: 'Cancel',
            clearLabel: 'Clear',
            saveLabel: 'Save',
          ),
        ),
      ),
    );

    await _pumpScreen(tester);
    expect(find.text('Daily-1'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Weekly'));
    await _pumpScreen(tester);
    expect(find.text('Weekly-1'), findsOneWidget);
    expect(find.text('Daily-1'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Feed'));
    await _pumpScreen(tester);
    expect(find.text('Feed-1'), findsOneWidget);
    final table = tester.widget<TableView>(find.byType(TableView));
    final delegate = table.delegate as TableCellBuilderDelegate;
    expect(delegate.pinnedRowCount, 2);

    await tester.tap(find.text('30').first);
    await _pumpScreen(tester);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Edit Feed quantity'), findsOneWidget);
    expect(find.text('Section: Feed • Record: Feed-1'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Updated');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _pumpScreen(tester);
    expect(find.text('Updated'), findsOneWidget);
  });
}

Future<void> _pumpScreen(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

class _FakeWorkbookRepository implements WorkbookRepository {
  _FakeWorkbookRepository()
    : _workbook = WorkbookModel(
        schemaVersion: 1,
        workbookId: 'file_9_v1',
        fileId: 9,
        version: 1,
        displayName: 'Demo workbook',
        locale: 'en',
        styles: const [
          CellStyleModel(
            id: 's1',
            fontSize: 14,
            fontWeight: 600,
            textColor: '#111111',
            backgroundColor: '#FFFFFF',
            horizontalAlign: 'left',
            verticalAlign: 'middle',
            border: CellBorderModel(),
            textDirection: 'auto',
            numberFormat: null,
            wrapText: false,
          ),
        ],
        sheets: const [
          SheetModel(
            id: 'daily',
            name: 'Daily',
            rows: 3,
            columns: 2,
            defaultRowHeight: 36,
            defaultColumnWidth: 140,
            mergedRanges: [],
            rowDimensions: [],
            columnDimensions: [],
          ),
          SheetModel(
            id: 'weekly',
            name: 'Weekly',
            rows: 3,
            columns: 2,
            defaultRowHeight: 36,
            defaultColumnWidth: 140,
            mergedRanges: [],
            rowDimensions: [],
            columnDimensions: [],
          ),
          SheetModel(
            id: 'feed',
            name: 'Feed',
            rows: 3,
            columns: 2,
            defaultRowHeight: 36,
            defaultColumnWidth: 140,
            mergedRanges: [],
            rowDimensions: [],
            columnDimensions: [],
          ),
        ],
      ),
      _sheets = {
        'daily': const SheetModel(
          id: 'daily',
          name: 'Daily',
          rows: 3,
          columns: 2,
          defaultRowHeight: 36,
          defaultColumnWidth: 140,
          mergedRanges: [],
          rowDimensions: [],
          columnDimensions: [],
          cells: [
            CellModel(
              row: 1,
              col: 1,
              type: 'string',
              rawValue: 'Item',
              displayValue: 'Item',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 1,
              col: 2,
              type: 'string',
              rawValue: 'Daily value',
              displayValue: 'Daily value',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 2,
              col: 1,
              type: 'string',
              rawValue: 'Daily-1',
              displayValue: 'Daily-1',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 2,
              col: 2,
              type: 'string',
              rawValue: '15',
              displayValue: '15',
              formula: null,
              isEditable: true,
              styleId: 's1',
            ),
          ],
        ),
        'weekly': const SheetModel(
          id: 'weekly',
          name: 'Weekly',
          rows: 3,
          columns: 2,
          defaultRowHeight: 36,
          defaultColumnWidth: 140,
          mergedRanges: [],
          rowDimensions: [],
          columnDimensions: [],
          cells: [
            CellModel(
              row: 1,
              col: 1,
              type: 'string',
              rawValue: 'Item',
              displayValue: 'Item',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 1,
              col: 2,
              type: 'string',
              rawValue: 'Weekly value',
              displayValue: 'Weekly value',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 2,
              col: 1,
              type: 'string',
              rawValue: 'Weekly-1',
              displayValue: 'Weekly-1',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 2,
              col: 2,
              type: 'string',
              rawValue: '12',
              displayValue: '12',
              formula: null,
              isEditable: true,
              styleId: 's1',
            ),
          ],
        ),
        'feed': const SheetModel(
          id: 'feed',
          name: 'Feed',
          rows: 3,
          columns: 2,
          defaultRowHeight: 36,
          defaultColumnWidth: 140,
          mergedRanges: [],
          rowDimensions: [],
          columnDimensions: [],
          cells: [
            CellModel(
              row: 1,
              col: 1,
              type: 'string',
              rawValue: 'Item',
              displayValue: 'Item',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 1,
              col: 2,
              type: 'string',
              rawValue: 'Feed quantity',
              displayValue: 'Feed quantity',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 2,
              col: 1,
              type: 'string',
              rawValue: 'Feed-1',
              displayValue: 'Feed-1',
              formula: null,
              isEditable: false,
              styleId: 's1',
            ),
            CellModel(
              row: 2,
              col: 2,
              type: 'string',
              rawValue: '30',
              displayValue: '30',
              formula: null,
              isEditable: true,
              styleId: 's1',
            ),
          ],
        ),
      };

  final WorkbookModel _workbook;
  final Map<String, SheetModel> _sheets;
  final Map<String, WorkbookCellPatch> _patches = {};

  @override
  Future<WorkbookModel> loadManifest({
    required int fileId,
    bool forceRefresh = false,
  }) async {
    return _workbook;
  }

  @override
  Future<SheetModel> loadSheet({
    required int fileId,
    required int version,
    required String sheetId,
    required String userId,
    bool forceRefresh = false,
  }) async {
    return _sheets[sheetId]!;
  }

  @override
  Future<WorkbookStateModel> loadState({
    required int fileId,
    required int version,
    required String userId,
    bool forceRefresh = false,
  }) async {
    return WorkbookStateModel(
      fileId: fileId,
      version: version,
      patches: _patches.values.toList(growable: false),
    );
  }

  @override
  Future<WorkbookStateModel> saveState({
    required int fileId,
    required int version,
    required String userId,
    required List<WorkbookCellPatch> patches,
  }) async {
    _patches
      ..clear()
      ..addEntries(patches.map((patch) => MapEntry(patch.key, patch)));

    return WorkbookStateModel(
      fileId: fileId,
      version: version,
      patches: _patches.values.toList(growable: false),
    );
  }
}
