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
/// Localizable text configuration for [WorkbookViewerScreen].
class WorkbookViewerStrings {
  /// Creates a string bundle used by the workbook viewer UI.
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

  /// Tooltip shown on the refresh action in the app bar.
  final String refreshTooltip;

  /// Label used by retry buttons in error states.
  final String retryLabel;

  /// Status text shown while saving local changes.
  final String loadingChangesLabel;

  /// Status text shown while loading another sheet.
  final String loadingSheetLabel;

  /// Message shown when a workbook has no renderable sheets.
  final String noSheetsMessage;

  /// Message shown when the selected sheet has no cell payload yet.
  final String noSheetDataMessage;

  /// Label used by the edit dialog text field.
  final String editValueFieldLabel;

  /// Label for cancel actions in the edit dialog.
  final String cancelLabel;

  /// Label for clearing a cell in the edit dialog.
  final String clearLabel;

  /// Label for the primary save action in the edit dialog.
  final String saveLabel;

  /// Builds the summary line under the workbook title.
  final String Function(int version, int sheetCount) workbookSummaryBuilder;

  /// Builds the fallback title for editing a raw cell address.
  final String Function(String cellAddress) editCellTitleBuilder;

  /// Builds the edit dialog title when a field label is known.
  final String Function(String fieldLabel) editFieldTitleBuilder;

  /// Builds the edit dialog title when only a section label is known.
  final String Function(String sectionLabel) editSectionTitleBuilder;

  /// Builds the contextual section line shown in the edit dialog.
  final String Function(String sectionLabel) sectionContextBuilder;

  /// Builds the contextual record line shown in the edit dialog.
  final String Function(String recordLabel) recordContextBuilder;
}
