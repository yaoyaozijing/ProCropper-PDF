// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ProCropper PDF';

  @override
  String get settings => 'Settings';

  @override
  String get themeSettings => 'Theme Settings';

  @override
  String get appearanceSettings => 'Appearance Settings';

  @override
  String get tips => 'Tip';

  @override
  String get processing => 'Processing';

  @override
  String get processingTask => 'Processing task...';

  @override
  String get cropPdf => 'Crop PDF';

  @override
  String get batchCrop => 'Batch Crop';

  @override
  String get perPageCrop => 'Precise Per-Page Crop';

  @override
  String get perPageCropTooltip =>
      'Detects each page on its own at high resolution. Most precise; suited to documents with irregular layouts';

  @override
  String get perPageLayout => 'Per Page';

  @override
  String get perPageModeLabel => 'Precise Per-Page';

  @override
  String get perPageModeDescription =>
      'Each page is its own group, detected at high resolution; the grouping options below are ignored';

  @override
  String get perPageDetecting => 'Detecting crops page by page...';

  @override
  String get batchCropUnsupported =>
      'Batch crop is not supported on this platform.';

  @override
  String get batchCropDialogTitle => 'Batch Crop';

  @override
  String get batchCropDialogDescription =>
      'Choose the input and output folders, then configure this batch crop task.';

  @override
  String get batchCropPathSection => 'Folders';

  @override
  String get batchCropOptionsSection => 'Options';

  @override
  String get batchCropRecursive =>
      'Include subfolders and preserve folder structure on export';

  @override
  String get batchCropRecursiveDescription =>
      'When enabled, subfolders are scanned recursively and cropped PDFs keep their relative paths.';

  @override
  String get useOriginalFileNameForExport => 'Use Original File Name on Export';

  @override
  String get useOriginalFileNameForExportDescription =>
      'When enabled, exports keep the original PDF file name instead of appending a cropped suffix.';

  @override
  String get selectBatchInputDirectory => 'Select Input Folder';

  @override
  String get selectBatchOutputDirectory => 'Select Output Folder';

  @override
  String get batchPathNotSelected => 'Not selected';

  @override
  String get chooseFolder => 'Choose Folder';

  @override
  String get changeFolder => 'Change Folder';

  @override
  String get startBatchCrop => 'Start Batch Crop';

  @override
  String get batching => 'Batch Processing';

  @override
  String get batchPreparing => 'Preparing batch crop task...';

  @override
  String get batchFailedToReadSourceFile => 'Failed to read source file';

  @override
  String get releaseToImportPdf => 'Release to import PDF';

  @override
  String get dropPdfToOpen =>
      'Drop a PDF file here to open it directly in the editor.';

  @override
  String get pickOrDropPdf =>
      'Pick a PDF or drag one into this area to start editing.';

  @override
  String get pickPdfOnly => 'Pick a PDF to start editing.';

  @override
  String get openPdfFailedPrefix => 'Failed to open PDF: ';

  @override
  String get passwordProtectedPdf => 'Password-Protected PDF';

  @override
  String get pdfPassword => 'Password';

  @override
  String get wrongPdfPassword => 'Incorrect password. Please try again.';

  @override
  String get passwordRequiredToOpenPdf =>
      'This PDF requires a password to open.';

  @override
  String get batchPasswordSkipped =>
      'Password entry was cancelled, and this file was skipped.';

  @override
  String get pleaseDropPdf => 'Please drop a PDF file.';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get save => 'Save';

  @override
  String get share => 'Share';

  @override
  String get export => 'Export';

  @override
  String get open => 'Open';

  @override
  String get reopenPdf => 'Reopen PDF';

  @override
  String get openPdf => 'Open PDF';

  @override
  String get revealFile => 'Reveal File';

  @override
  String get exportCompleted => 'Export Complete';

  @override
  String get exportFailed => 'Export Failed';

  @override
  String get exportingInBackground => 'Exporting in Background';

  @override
  String get exportShareOpened => 'Share sheet opened.';

  @override
  String get chooseExportMethodTitle => 'Export PDF';

  @override
  String get chooseExportMethodDescription =>
      'Choose how to export. Save writes to your chosen location, while Share exports first and then opens the system share sheet.';

  @override
  String get doNotAskAgain => 'Don\'t ask again';

  @override
  String get rememberExportChoice =>
      'Use this export method by default from now on.';

  @override
  String get saveCroppedPdf => 'Save Cropped PDF';

  @override
  String get clusterPanelOpen => 'Open Groups Panel';

  @override
  String get collapseClusterPanel => 'Collapse Groups Panel';

  @override
  String get expandClusterPanel => 'Expand Groups Panel';

  @override
  String get collapseToolbar => 'Collapse Toolbar';

  @override
  String get expandToolbar => 'Expand Toolbar';

  @override
  String get toolMenu => 'Tools Menu';

  @override
  String get toolSection => 'Tools';

  @override
  String get cropPreview => 'Crop Preview';

  @override
  String get previousPage => 'Previous';

  @override
  String get nextPage => 'Next';

  @override
  String get pageNumber => 'Page';

  @override
  String get zoomOut => 'Zoom Out';

  @override
  String get zoomIn => 'Zoom In';

  @override
  String get recalculateCurrent => 'Recalculate Current';

  @override
  String get recalculateAll => 'Recalculate All';

  @override
  String get addCropRect => 'Add Crop Box';

  @override
  String get removeCurrentRect => 'Remove Current Box';

  @override
  String get splitHorizontal => 'Split Horizontally';

  @override
  String get splitVertical => 'Split Vertically';

  @override
  String get expandToFullPage => 'Expand to Full Page';

  @override
  String get copyPreset => 'Copy Preset';

  @override
  String get pastePreset => 'Paste Preset';

  @override
  String get applyToAll => 'Apply to All';

  @override
  String get applyToEven => 'Apply to Even';

  @override
  String get applyToOdd => 'Apply to Odd';

  @override
  String get noExcludedPages => 'none';

  @override
  String get locatePageHint => 'Enter a page number to locate its group';

  @override
  String get confirmLocate => 'Confirm';

  @override
  String get locate => 'Locate';

  @override
  String get collapse => 'Collapse';

  @override
  String get reset => 'Reset';

  @override
  String get merge => 'Merge';

  @override
  String get create => 'Create';

  @override
  String get regroupSettings => 'Regroup Settings';

  @override
  String get separateOddEven => 'Separate Odd/Even Pages';

  @override
  String get separateOddEvenDescription =>
      'When disabled, odd and even pages can be merged into the same size-based groups.';

  @override
  String get smartGroupingLevel => 'Smart Grouping Level';

  @override
  String get edgeFilterPercentage => 'Edge Filter Percentages';

  @override
  String get edgeFilterDescription =>
      'These edge percentages are ignored before grouping analysis and auto-detection.';

  @override
  String get ignoreHeaderFooter => 'Ignore Header/Footer';

  @override
  String get ignoreSideMarks => 'Ignore Side Marks';

  @override
  String get gentleFilter => 'Gentle Filter';

  @override
  String get leftPercent => 'Left %';

  @override
  String get topPercent => 'Top %';

  @override
  String get rightPercent => 'Right %';

  @override
  String get bottomPercent => 'Bottom %';

  @override
  String get excludedPages => 'Excluded Pages';

  @override
  String get pageRangeExample => 'For example: 1, 3, 5-8';

  @override
  String get excludedPagesDescription =>
      'These pages are excluded from automatic grouping and preview generation.';

  @override
  String get createGroupTitle => 'Create Group';

  @override
  String get createGroupDescription =>
      'Enter the pages to move into a new group. Those pages will be removed from other groups automatically.';

  @override
  String get createGroupAction => 'Create Group';

  @override
  String get invalidPageSelection => 'Please enter valid page numbers.';

  @override
  String get pageNotFoundInAnyGroup => 'That page was not found in any group.';

  @override
  String get lockAspectRatio => 'Lock Aspect Ratio';

  @override
  String get lockAspectRatioDescription =>
      'Keep the selected crop box at the specified aspect ratio when dragging.';

  @override
  String get width => 'Width';

  @override
  String get height => 'Height';

  @override
  String get aspectRatioPositive =>
      'Width and height must both be greater than 0.';

  @override
  String get groupingLevelBasic => 'Basic';

  @override
  String get groupingLevelBalanced => 'Balanced';

  @override
  String get groupingLevelStrict => 'Strict';

  @override
  String get revealFileUnsupported =>
      'Revealing the exported file is not supported on this platform.';

  @override
  String get openPdfUnsupported =>
      'Opening exported PDFs is not supported on this platform.';

  @override
  String get outlierPage => 'Outlier';

  @override
  String get darkMode => 'Dark';

  @override
  String get lightMode => 'Light';

  @override
  String get systemMode => 'Follow System';

  @override
  String get language => 'Language';

  @override
  String get simplifiedChinese => 'Simplified Chinese';

  @override
  String get english => 'English';

  @override
  String get japanese => 'Japanese';

  @override
  String get languageSettingsDescription =>
      'Follows the system by default, or you can force Chinese or English in the app.';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeColors => 'Theme Colors';

  @override
  String get oledOptimization => 'OLED Optimization';

  @override
  String get enableOledOptimization => 'OLED Optimization';

  @override
  String get oledOnlyInDark => 'Only takes effect in dark mode';

  @override
  String get oledConfigurableOnlyInDark => 'Only configurable in dark mode';

  @override
  String get enableEInkOptimization => 'E-Ink Optimization';

  @override
  String get eInkOnlyInLight =>
      'Only takes effect in light mode. Disables animations and switches to a white background with pure black accents.';

  @override
  String get eInkConfigurableOnlyInLight => 'Only configurable in light mode';

  @override
  String get jade => 'Jade';

  @override
  String get amber => 'Amber';

  @override
  String get ocean => 'Ocean';

  @override
  String get coral => 'Coral';

  @override
  String get ruby => 'Ruby';

  @override
  String get graphite => 'Graphite';

  @override
  String get documents => 'Documents';

  @override
  String get defaultGroupingMode => 'Default Grouping Mode';

  @override
  String get defaultGroupingModeDescription =>
      'This smart grouping level is used by default when opening PDFs.';

  @override
  String get defaultSeparateOddEvenForNewPdf => 'Separate Odd/Even by Default';

  @override
  String get defaultSeparateOddEvenForNewPdfDescription =>
      'New PDFs and batch crop tasks separate odd and even pages by default.';

  @override
  String get allowCropOutsidePage => 'Allow Crop Boxes Outside Page';

  @override
  String get allowCropOutsidePageDescription =>
      'When enabled, crop boxes can be dragged outside the page and the view can zoom out enough to leave margins around the page.';

  @override
  String get scaleWithWindowResize => 'Scale With Window Resize';

  @override
  String get scaleWithWindowResizeDescription =>
      'When enabled, the page preview refits as the window size changes. When disabled, the current size lock behavior is kept.';

  @override
  String get defaultExportMode => 'Default Export Mode';

  @override
  String get defaultExportModeDescription =>
      'Used for Android export. Choose ask every time, save directly, or share directly.';

  @override
  String get clearCache => 'Clear Cache';

  @override
  String get clearCacheDescription =>
      'Remove export cache and leftover files from the app temporary directory.';

  @override
  String get about => 'About';

  @override
  String get versionLabel => 'ProCropper PDF Version';

  @override
  String get loading => 'Loading...';

  @override
  String get thirdPartyLicenses => 'Third Party Licences';

  @override
  String get thirdPartyLicensesDescription =>
      'View third-party dependency licenses';

  @override
  String get groupingModeBasicDescription =>
      'Prioritizes basic size grouping for higher speed and fewer splits.';

  @override
  String get groupingModeBalancedDescription =>
      'Balances accuracy and group count. Recommended as the default.';

  @override
  String get groupingModeStrictDescription =>
      'More aggressively distinguishes layout differences. Best for documents with varied page structures.';

  @override
  String get askEveryTime => 'Ask Every Time';

  @override
  String get saveDirectly => 'Save Directly';

  @override
  String get shareDirectly => 'Share Directly';

  @override
  String get askEveryTimeDescription =>
      'Ask whether to save or share every time you export.';

  @override
  String get saveDirectlyDescription =>
      'Go straight to the save flow using the system document picker.';

  @override
  String get shareDirectlyDescription =>
      'Export directly to a temporary file and open the system share sheet.';

  @override
  String get loadingPdf => 'Loading PDF...';

  @override
  String get recalculatingCurrentAutoCrop =>
      'Recalculating auto crop for the current group...';

  @override
  String get recalculatingAllAutoCrop =>
      'Recalculating auto crop for all groups...';

  @override
  String get regrouping => 'Regrouping...';

  @override
  String get cannotMergeDifferentSizes =>
      'Cannot merge groups with different page sizes.';

  @override
  String get mergingGroups => 'Merging groups...';

  @override
  String get creatingGroup => 'Creating group...';

  @override
  String get preparingExport => 'Preparing export...';

  @override
  String get mixed => 'Mixed';

  @override
  String get even => 'Even';

  @override
  String get odd => 'Odd';

  @override
  String get mixedLayout => 'Mixed Layout';

  @override
  String get anomalyPage => 'Anomalous Page';

  @override
  String get outlierSuffix => 'Outlier';

  @override
  String get manualSinglePage => 'Manual Single Page';

  @override
  String get manualMixedGroup => 'Manual Mixed Group';

  @override
  String get manualGroup => 'Manual Group';

  @override
  String get writingSelectedLocation => 'Writing to the selected location...';

  @override
  String get readingSourceFile => 'Reading source file...';

  @override
  String get generatingExportFile => 'Generating export file...';

  @override
  String get writingToDisk => 'Writing to disk...';

  @override
  String get blankPage => 'Blank Page';

  @override
  String get heavyContentPage => 'Dense Content Page';

  @override
  String get titlePage => 'Title Page';

  @override
  String get headerProminent => 'Prominent Header';

  @override
  String get footerProminent => 'Prominent Footer';

  @override
  String get bodyPage => 'Body Page';

  @override
  String perPageGroupingReason(int width, int height) {
    return 'Precise per-page mode: this page is detected on its own ($width x $height)';
  }

  @override
  String batchScanningDirectory(String path) {
    return 'Scanning folder: $path';
  }

  @override
  String batchNoPdfFound(String path) {
    return 'No PDF files were found in: $path';
  }

  @override
  String batchProcessingFile(int current, int total, String fileName) {
    return 'Processing file $current / $total: $fileName';
  }

  @override
  String batchCompleted(int successCount, int failedCount) {
    return 'Batch crop finished. $successCount succeeded, $failedCount failed.';
  }

  @override
  String batchFailedWithDetails(String summary) {
    return 'Batch crop failed: $summary';
  }

  @override
  String batchPartialFailureSummary(
    int successCount,
    int failedCount,
    String details,
  ) {
    return 'Batch crop finished. $successCount succeeded, $failedCount failed.\n$details';
  }

  @override
  String passwordRequiredForPdf(String fileName) {
    return 'Enter the password for \"$fileName\".';
  }

  @override
  String batchPasswordPromptTitle(String fileName) {
    return 'Enter password for \"$fileName\"';
  }

  @override
  String notPdfInLaunchArgs(String path) {
    return 'The launch argument is not a PDF: $path';
  }

  @override
  String externalPdfFailed(String error) {
    return 'Failed to receive external PDF: $error';
  }

  @override
  String externalPdfOpenFailed(String error) {
    return 'Failed to open external PDF: $error';
  }

  @override
  String exportFailedWithError(String error) {
    return 'Export failed: $error';
  }

  @override
  String previewPageLabel(int pageNumber) {
    return 'Page $pageNumber';
  }

  @override
  String pageCountWithCurrent(int current, int total) {
    return '$current / $total';
  }

  @override
  String totalPageCount(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total pages',
      one: '1 page',
    );
    return '$_temp0 total';
  }

  @override
  String summaryText(
    int pageCount,
    int clusterCount,
    String excludedText,
    String filterText,
  ) {
    return '$pageCount pages, $clusterCount groups, excluded $excludedText, filter $filterText';
  }

  @override
  String excludedPagesLabel(String ranges) {
    return 'pages $ranges';
  }

  @override
  String regroupFailed(String error) {
    return 'Failed to regroup: $error';
  }

  @override
  String mergeFailed(String error) {
    return 'Failed to merge groups: $error';
  }

  @override
  String totalPagesHelper(int pageCount) {
    return 'Total pages: $pageCount';
  }

  @override
  String createGroupFailed(String error) {
    return 'Failed to create group: $error';
  }

  @override
  String pageOutOfRange(int pageCount) {
    return 'Page number out of range. Enter a number between 1 and $pageCount.';
  }

  @override
  String locatePageFailed(String error) {
    return 'Failed to locate page: $error';
  }

  @override
  String cropBoxTitle(int index) {
    return 'Crop Box #$index';
  }

  @override
  String pixelLeft(String value) {
    return 'Left $value px';
  }

  @override
  String pixelTop(String value) {
    return 'Top $value px';
  }

  @override
  String pixelRight(String value) {
    return 'Right $value px';
  }

  @override
  String pixelBottom(String value) {
    return 'Bottom $value px';
  }

  @override
  String pixelSize(String width, String height) {
    return 'Width $width px  Height $height px';
  }

  @override
  String aspectRatioFailed(String error) {
    return 'Failed to set aspect ratio: $error';
  }

  @override
  String invalidPageFormat(String part) {
    return 'Invalid page format: $part';
  }

  @override
  String invalidPercentFormat(String text) {
    return 'Invalid filter percentage: $text';
  }

  @override
  String edgeFilterSummary(
    String left,
    String top,
    String right,
    String bottom,
  ) {
    return 'L$left T$top R$right B$bottom';
  }

  @override
  String croppedFileName(String baseName) {
    return '${baseName}_cropped.pdf';
  }

  @override
  String revealFileFailed(String error) {
    return 'Failed to reveal file: $error';
  }

  @override
  String openPdfFailed(String error) {
    return 'Failed to open PDF: $error';
  }

  @override
  String pageCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Failed to clear cache: $error';
  }

  @override
  String clusterTitle(
    String parity,
    String layout,
    int pageCount,
    String samplePages,
    String suffix,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      pageCount,
      locale: localeName,
      other: '$pageCount pages',
      one: '1 page',
    );
    return '$parity · $layout ($_temp0) [$samplePages$suffix]';
  }

  @override
  String processingPage(int current, int total) {
    return 'Processing page $current / $total...';
  }

  @override
  String cacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cleared $count cached items.',
      one: 'Cleared 1 cached item.',
      zero: 'No cache found to clear.',
    );
    return '$_temp0';
  }

  @override
  String reasonParity(String parity) {
    return 'Parity: $parity';
  }

  @override
  String reasonSizeBucket(int width, int height) {
    return 'Size bucket: $width x $height';
  }

  @override
  String reasonLayout(String layout) {
    return 'Layout label: $layout';
  }

  @override
  String reasonPageCount(int pageCount) {
    return 'Pages: $pageCount';
  }

  @override
  String get reasonSmartSplit => 'Refinement: smart layout fingerprint split';

  @override
  String get reasonBasicOnly => 'Refinement: basic size grouping only';

  @override
  String get reasonOutlierNote =>
      'Note: this group was automatically split out as an outlier page';

  @override
  String get reasonManualSplit => 'Refinement: manually created group';
}
