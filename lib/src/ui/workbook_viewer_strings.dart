import 'package:flutter/foundation.dart';

String _defaultWorkbookSummary(int version, int sheetCount) {
  return 'Version $version • $sheetCount sheets';
}

String _defaultEditCellTitle(String cellAddress) {
  return 'Edit cell $cellAddress';
}

String _defaultEditFieldTitle(String fieldLabel) {
  return 'Edit $fieldLabel';
}

String _defaultEditSectionTitle(String sectionLabel) {
  return 'Edit within $sectionLabel';
}

String _defaultSectionContext(String sectionLabel) {
  return 'Section: $sectionLabel';
}

String _defaultRecordContext(String recordLabel) {
  return 'Record: $recordLabel';
}

@immutable
class WorkbookViewerStrings {
  const WorkbookViewerStrings({
    this.refreshTooltip = 'Refresh workbook',
    this.retryLabel = 'Retry',
    this.loadingChangesLabel = 'Saving changes...',
    this.loadingSheetLabel = 'Loading sheet...',
    this.noSheetsMessage = 'No sheets are ready to display for this workbook.',
    this.noSheetDataMessage = 'This sheet has no displayable data yet.',
    this.editValueFieldLabel = 'New value',
    this.cancelLabel = 'Cancel',
    this.clearLabel = 'Clear',
    this.saveLabel = 'Save',
    this.workbookSummaryBuilder = _defaultWorkbookSummary,
    this.editCellTitleBuilder = _defaultEditCellTitle,
    this.editFieldTitleBuilder = _defaultEditFieldTitle,
    this.editSectionTitleBuilder = _defaultEditSectionTitle,
    this.sectionContextBuilder = _defaultSectionContext,
    this.recordContextBuilder = _defaultRecordContext,
  });

  final String refreshTooltip;
  final String retryLabel;
  final String loadingChangesLabel;
  final String loadingSheetLabel;
  final String noSheetsMessage;
  final String noSheetDataMessage;
  final String editValueFieldLabel;
  final String cancelLabel;
  final String clearLabel;
  final String saveLabel;
  final String Function(int version, int sheetCount) workbookSummaryBuilder;
  final String Function(String cellAddress) editCellTitleBuilder;
  final String Function(String fieldLabel) editFieldTitleBuilder;
  final String Function(String sectionLabel) editSectionTitleBuilder;
  final String Function(String sectionLabel) sectionContextBuilder;
  final String Function(String recordLabel) recordContextBuilder;
}
