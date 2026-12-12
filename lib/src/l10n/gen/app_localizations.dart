import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ProCropper PDF'**
  String get appName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @themeSettings.
  ///
  /// In en, this message translates to:
  /// **'Theme Settings'**
  String get themeSettings;

  /// No description provided for @appearanceSettings.
  ///
  /// In en, this message translates to:
  /// **'Appearance Settings'**
  String get appearanceSettings;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get tips;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @processingTask.
  ///
  /// In en, this message translates to:
  /// **'Processing task...'**
  String get processingTask;

  /// No description provided for @cropPdf.
  ///
  /// In en, this message translates to:
  /// **'Crop PDF'**
  String get cropPdf;

  /// No description provided for @batchCrop.
  ///
  /// In en, this message translates to:
  /// **'Batch Crop'**
  String get batchCrop;

  /// No description provided for @perPageCrop.
  ///
  /// In en, this message translates to:
  /// **'Precise Per-Page Crop'**
  String get perPageCrop;

  /// No description provided for @perPageCropTooltip.
  ///
  /// In en, this message translates to:
  /// **'Detects each page on its own at high resolution. Most precise; suited to documents with irregular layouts'**
  String get perPageCropTooltip;

  /// No description provided for @perPageLayout.
  ///
  /// In en, this message translates to:
  /// **'Per Page'**
  String get perPageLayout;

  /// No description provided for @perPageModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Precise Per-Page'**
  String get perPageModeLabel;

  /// No description provided for @perPageModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Each page is its own group, detected at high resolution; the grouping options below are ignored'**
  String get perPageModeDescription;

  /// No description provided for @perPageDetecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting crops page by page...'**
  String get perPageDetecting;

  /// No description provided for @batchCropUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Batch crop is not supported on this platform.'**
  String get batchCropUnsupported;

  /// No description provided for @batchCropDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch Crop'**
  String get batchCropDialogTitle;

  /// No description provided for @batchCropDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the input and output folders, then configure this batch crop task.'**
  String get batchCropDialogDescription;

  /// No description provided for @batchCropPathSection.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get batchCropPathSection;

  /// No description provided for @batchCropOptionsSection.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get batchCropOptionsSection;

  /// No description provided for @batchCropRecursive.
  ///
  /// In en, this message translates to:
  /// **'Include subfolders and preserve folder structure on export'**
  String get batchCropRecursive;

  /// No description provided for @batchCropRecursiveDescription.
  ///
  /// In en, this message translates to:
  /// **'When enabled, subfolders are scanned recursively and cropped PDFs keep their relative paths.'**
  String get batchCropRecursiveDescription;

  /// No description provided for @useOriginalFileNameForExport.
  ///
  /// In en, this message translates to:
  /// **'Use Original File Name on Export'**
  String get useOriginalFileNameForExport;

  /// No description provided for @useOriginalFileNameForExportDescription.
  ///
  /// In en, this message translates to:
  /// **'When enabled, exports keep the original PDF file name instead of appending a cropped suffix.'**
  String get useOriginalFileNameForExportDescription;

  /// No description provided for @selectBatchInputDirectory.
  ///
  /// In en, this message translates to:
  /// **'Select Input Folder'**
  String get selectBatchInputDirectory;

  /// No description provided for @selectBatchOutputDirectory.
  ///
  /// In en, this message translates to:
  /// **'Select Output Folder'**
  String get selectBatchOutputDirectory;

  /// No description provided for @batchPathNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get batchPathNotSelected;

  /// No description provided for @chooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose Folder'**
  String get chooseFolder;

  /// No description provided for @changeFolder.
  ///
  /// In en, this message translates to:
  /// **'Change Folder'**
  String get changeFolder;

  /// No description provided for @startBatchCrop.
  ///
  /// In en, this message translates to:
  /// **'Start Batch Crop'**
  String get startBatchCrop;

  /// No description provided for @batching.
  ///
  /// In en, this message translates to:
  /// **'Batch Processing'**
  String get batching;

  /// No description provided for @batchPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing batch crop task...'**
  String get batchPreparing;

  /// No description provided for @batchFailedToReadSourceFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to read source file'**
  String get batchFailedToReadSourceFile;

  /// No description provided for @releaseToImportPdf.
  ///
  /// In en, this message translates to:
  /// **'Release to import PDF'**
  String get releaseToImportPdf;

  /// No description provided for @dropPdfToOpen.
  ///
  /// In en, this message translates to:
  /// **'Drop a PDF file here to open it directly in the editor.'**
  String get dropPdfToOpen;

  /// No description provided for @pickOrDropPdf.
  ///
  /// In en, this message translates to:
  /// **'Pick a PDF or drag one into this area to start editing.'**
  String get pickOrDropPdf;

  /// No description provided for @pickPdfOnly.
  ///
  /// In en, this message translates to:
  /// **'Pick a PDF to start editing.'**
  String get pickPdfOnly;

  /// No description provided for @openPdfFailedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Failed to open PDF: '**
  String get openPdfFailedPrefix;

  /// No description provided for @passwordProtectedPdf.
  ///
  /// In en, this message translates to:
  /// **'Password-Protected PDF'**
  String get passwordProtectedPdf;

  /// No description provided for @pdfPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get pdfPassword;

  /// No description provided for @wrongPdfPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get wrongPdfPassword;

  /// No description provided for @passwordRequiredToOpenPdf.
  ///
  /// In en, this message translates to:
  /// **'This PDF requires a password to open.'**
  String get passwordRequiredToOpenPdf;

  /// No description provided for @batchPasswordSkipped.
  ///
  /// In en, this message translates to:
  /// **'Password entry was cancelled, and this file was skipped.'**
  String get batchPasswordSkipped;

  /// No description provided for @pleaseDropPdf.
  ///
  /// In en, this message translates to:
  /// **'Please drop a PDF file.'**
  String get pleaseDropPdf;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @reopenPdf.
  ///
  /// In en, this message translates to:
  /// **'Reopen PDF'**
  String get reopenPdf;

  /// No description provided for @openPdf.
  ///
  /// In en, this message translates to:
  /// **'Open PDF'**
  String get openPdf;

  /// No description provided for @revealFile.
  ///
  /// In en, this message translates to:
  /// **'Reveal File'**
  String get revealFile;

  /// No description provided for @exportCompleted.
  ///
  /// In en, this message translates to:
  /// **'Export Complete'**
  String get exportCompleted;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export Failed'**
  String get exportFailed;

  /// No description provided for @exportingInBackground.
  ///
  /// In en, this message translates to:
  /// **'Exporting in Background'**
  String get exportingInBackground;

  /// No description provided for @exportShareOpened.
  ///
  /// In en, this message translates to:
  /// **'Share sheet opened.'**
  String get exportShareOpened;

  /// No description provided for @chooseExportMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get chooseExportMethodTitle;

  /// No description provided for @chooseExportMethodDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how to export. Save writes to your chosen location, while Share exports first and then opens the system share sheet.'**
  String get chooseExportMethodDescription;

  /// No description provided for @doNotAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get doNotAskAgain;

  /// No description provided for @rememberExportChoice.
  ///
  /// In en, this message translates to:
  /// **'Use this export method by default from now on.'**
  String get rememberExportChoice;

  /// No description provided for @saveCroppedPdf.
  ///
  /// In en, this message translates to:
  /// **'Save Cropped PDF'**
  String get saveCroppedPdf;

  /// No description provided for @clusterPanelOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Groups Panel'**
  String get clusterPanelOpen;

  /// No description provided for @collapseClusterPanel.
  ///
  /// In en, this message translates to:
  /// **'Collapse Groups Panel'**
  String get collapseClusterPanel;

  /// No description provided for @expandClusterPanel.
  ///
  /// In en, this message translates to:
  /// **'Expand Groups Panel'**
  String get expandClusterPanel;

  /// No description provided for @collapseToolbar.
  ///
  /// In en, this message translates to:
  /// **'Collapse Toolbar'**
  String get collapseToolbar;

  /// No description provided for @expandToolbar.
  ///
  /// In en, this message translates to:
  /// **'Expand Toolbar'**
  String get expandToolbar;

  /// No description provided for @toolMenu.
  ///
  /// In en, this message translates to:
  /// **'Tools Menu'**
  String get toolMenu;

  /// No description provided for @toolSection.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolSection;

  /// No description provided for @cropPreview.
  ///
  /// In en, this message translates to:
  /// **'Crop Preview'**
  String get cropPreview;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPage;

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get pageNumber;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom Out'**
  String get zoomOut;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom In'**
  String get zoomIn;

  /// No description provided for @recalculateCurrent.
  ///
  /// In en, this message translates to:
  /// **'Recalculate Current'**
  String get recalculateCurrent;

  /// No description provided for @recalculateAll.
  ///
  /// In en, this message translates to:
  /// **'Recalculate All'**
  String get recalculateAll;

  /// No description provided for @addCropRect.
  ///
  /// In en, this message translates to:
  /// **'Add Crop Box'**
  String get addCropRect;

  /// No description provided for @removeCurrentRect.
  ///
  /// In en, this message translates to:
  /// **'Remove Current Box'**
  String get removeCurrentRect;

  /// No description provided for @splitHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Split Horizontally'**
  String get splitHorizontal;

  /// No description provided for @splitVertical.
  ///
  /// In en, this message translates to:
  /// **'Split Vertically'**
  String get splitVertical;

  /// No description provided for @expandToFullPage.
  ///
  /// In en, this message translates to:
  /// **'Expand to Full Page'**
  String get expandToFullPage;

  /// No description provided for @copyPreset.
  ///
  /// In en, this message translates to:
  /// **'Copy Preset'**
  String get copyPreset;

  /// No description provided for @pastePreset.
  ///
  /// In en, this message translates to:
  /// **'Paste Preset'**
  String get pastePreset;

  /// No description provided for @applyToAll.
  ///
  /// In en, this message translates to:
  /// **'Apply to All'**
  String get applyToAll;

  /// No description provided for @applyToEven.
  ///
  /// In en, this message translates to:
  /// **'Apply to Even'**
  String get applyToEven;

  /// No description provided for @applyToOdd.
  ///
  /// In en, this message translates to:
  /// **'Apply to Odd'**
  String get applyToOdd;

  /// No description provided for @noExcludedPages.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get noExcludedPages;

  /// No description provided for @locatePageHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a page number to locate its group'**
  String get locatePageHint;

  /// No description provided for @confirmLocate.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmLocate;

  /// No description provided for @locate.
  ///
  /// In en, this message translates to:
  /// **'Locate'**
  String get locate;

  /// No description provided for @collapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapse;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @regroupSettings.
  ///
  /// In en, this message translates to:
  /// **'Regroup Settings'**
  String get regroupSettings;

  /// No description provided for @separateOddEven.
  ///
  /// In en, this message translates to:
  /// **'Separate Odd/Even Pages'**
  String get separateOddEven;

  /// No description provided for @separateOddEvenDescription.
  ///
  /// In en, this message translates to:
  /// **'When disabled, odd and even pages can be merged into the same size-based groups.'**
  String get separateOddEvenDescription;

  /// No description provided for @smartGroupingLevel.
  ///
  /// In en, this message translates to:
  /// **'Smart Grouping Level'**
  String get smartGroupingLevel;

  /// No description provided for @edgeFilterPercentage.
  ///
  /// In en, this message translates to:
  /// **'Edge Filter Percentages'**
  String get edgeFilterPercentage;

  /// No description provided for @edgeFilterDescription.
  ///
  /// In en, this message translates to:
  /// **'These edge percentages are ignored before grouping analysis and auto-detection.'**
  String get edgeFilterDescription;

  /// No description provided for @ignoreHeaderFooter.
  ///
  /// In en, this message translates to:
  /// **'Ignore Header/Footer'**
  String get ignoreHeaderFooter;

  /// No description provided for @ignoreSideMarks.
  ///
  /// In en, this message translates to:
  /// **'Ignore Side Marks'**
  String get ignoreSideMarks;

  /// No description provided for @gentleFilter.
  ///
  /// In en, this message translates to:
  /// **'Gentle Filter'**
  String get gentleFilter;

  /// No description provided for @leftPercent.
  ///
  /// In en, this message translates to:
  /// **'Left %'**
  String get leftPercent;

  /// No description provided for @topPercent.
  ///
  /// In en, this message translates to:
  /// **'Top %'**
  String get topPercent;

  /// No description provided for @rightPercent.
  ///
  /// In en, this message translates to:
  /// **'Right %'**
  String get rightPercent;

  /// No description provided for @bottomPercent.
  ///
  /// In en, this message translates to:
  /// **'Bottom %'**
  String get bottomPercent;

  /// No description provided for @excludedPages.
  ///
  /// In en, this message translates to:
  /// **'Excluded Pages'**
  String get excludedPages;

  /// No description provided for @pageRangeExample.
  ///
  /// In en, this message translates to:
  /// **'For example: 1, 3, 5-8'**
  String get pageRangeExample;

  /// No description provided for @excludedPagesDescription.
  ///
  /// In en, this message translates to:
  /// **'These pages are excluded from automatic grouping and preview generation.'**
  String get excludedPagesDescription;

  /// No description provided for @createGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get createGroupTitle;

  /// No description provided for @createGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the pages to move into a new group. Those pages will be removed from other groups automatically.'**
  String get createGroupDescription;

  /// No description provided for @createGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get createGroupAction;

  /// No description provided for @invalidPageSelection.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid page numbers.'**
  String get invalidPageSelection;

  /// No description provided for @pageNotFoundInAnyGroup.
  ///
  /// In en, this message translates to:
  /// **'That page was not found in any group.'**
  String get pageNotFoundInAnyGroup;

  /// No description provided for @lockAspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Lock Aspect Ratio'**
  String get lockAspectRatio;

  /// No description provided for @lockAspectRatioDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep the selected crop box at the specified aspect ratio when dragging.'**
  String get lockAspectRatioDescription;

  /// No description provided for @width.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get width;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @aspectRatioPositive.
  ///
  /// In en, this message translates to:
  /// **'Width and height must both be greater than 0.'**
  String get aspectRatioPositive;

  /// No description provided for @groupingLevelBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get groupingLevelBasic;

  /// No description provided for @groupingLevelBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get groupingLevelBalanced;

  /// No description provided for @groupingLevelStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get groupingLevelStrict;

  /// No description provided for @revealFileUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Revealing the exported file is not supported on this platform.'**
  String get revealFileUnsupported;

  /// No description provided for @openPdfUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Opening exported PDFs is not supported on this platform.'**
  String get openPdfUnsupported;

  /// No description provided for @outlierPage.
  ///
  /// In en, this message translates to:
  /// **'Outlier'**
  String get outlierPage;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// No description provided for @systemMode.
  ///
  /// In en, this message translates to:
  /// **'Follow System'**
  String get systemMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @simplifiedChinese.
  ///
  /// In en, this message translates to:
  /// **'Simplified Chinese'**
  String get simplifiedChinese;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @japanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get japanese;

  /// No description provided for @languageSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Follows the system by default, or you can force Chinese or English in the app.'**
  String get languageSettingsDescription;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeColors.
  ///
  /// In en, this message translates to:
  /// **'Theme Colors'**
  String get themeColors;

  /// No description provided for @oledOptimization.
  ///
  /// In en, this message translates to:
  /// **'OLED Optimization'**
  String get oledOptimization;

  /// No description provided for @enableOledOptimization.
  ///
  /// In en, this message translates to:
  /// **'OLED Optimization'**
  String get enableOledOptimization;

  /// No description provided for @oledOnlyInDark.
  ///
  /// In en, this message translates to:
  /// **'Only takes effect in dark mode'**
  String get oledOnlyInDark;

  /// No description provided for @oledConfigurableOnlyInDark.
  ///
  /// In en, this message translates to:
  /// **'Only configurable in dark mode'**
  String get oledConfigurableOnlyInDark;

  /// No description provided for @enableEInkOptimization.
  ///
  /// In en, this message translates to:
  /// **'E-Ink Optimization'**
  String get enableEInkOptimization;

  /// No description provided for @eInkOnlyInLight.
  ///
  /// In en, this message translates to:
  /// **'Only takes effect in light mode. Disables animations and switches to a white background with pure black accents.'**
  String get eInkOnlyInLight;

  /// No description provided for @eInkConfigurableOnlyInLight.
  ///
  /// In en, this message translates to:
  /// **'Only configurable in light mode'**
  String get eInkConfigurableOnlyInLight;

  /// No description provided for @jade.
  ///
  /// In en, this message translates to:
  /// **'Jade'**
  String get jade;

  /// No description provided for @amber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get amber;

  /// No description provided for @ocean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get ocean;

  /// No description provided for @coral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get coral;

  /// No description provided for @ruby.
  ///
  /// In en, this message translates to:
  /// **'Ruby'**
  String get ruby;

  /// No description provided for @graphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get graphite;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

  /// No description provided for @defaultGroupingMode.
  ///
  /// In en, this message translates to:
  /// **'Default Grouping Mode'**
  String get defaultGroupingMode;

  /// No description provided for @defaultGroupingModeDescription.
  ///
  /// In en, this message translates to:
  /// **'This smart grouping level is used by default when opening PDFs.'**
  String get defaultGroupingModeDescription;

  /// No description provided for @defaultSeparateOddEvenForNewPdf.
  ///
  /// In en, this message translates to:
  /// **'Separate Odd/Even by Default'**
  String get defaultSeparateOddEvenForNewPdf;

  /// No description provided for @defaultSeparateOddEvenForNewPdfDescription.
  ///
  /// In en, this message translates to:
  /// **'New PDFs and batch crop tasks separate odd and even pages by default.'**
  String get defaultSeparateOddEvenForNewPdfDescription;

  /// No description provided for @allowCropOutsidePage.
  ///
  /// In en, this message translates to:
  /// **'Allow Crop Boxes Outside Page'**
  String get allowCropOutsidePage;

  /// No description provided for @allowCropOutsidePageDescription.
  ///
  /// In en, this message translates to:
  /// **'When enabled, crop boxes can be dragged outside the page and the view can zoom out enough to leave margins around the page.'**
  String get allowCropOutsidePageDescription;

  /// No description provided for @scaleWithWindowResize.
  ///
  /// In en, this message translates to:
  /// **'Scale With Window Resize'**
  String get scaleWithWindowResize;

  /// No description provided for @scaleWithWindowResizeDescription.
  ///
  /// In en, this message translates to:
  /// **'When enabled, the page preview refits as the window size changes. When disabled, the current size lock behavior is kept.'**
  String get scaleWithWindowResizeDescription;

  /// No description provided for @defaultExportMode.
  ///
  /// In en, this message translates to:
  /// **'Default Export Mode'**
  String get defaultExportMode;

  /// No description provided for @defaultExportModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Used for Android export. Choose ask every time, save directly, or share directly.'**
  String get defaultExportModeDescription;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get clearCache;

  /// No description provided for @clearCacheDescription.
  ///
  /// In en, this message translates to:
  /// **'Remove export cache and leftover files from the app temporary directory.'**
  String get clearCacheDescription;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'ProCropper PDF Version'**
  String get versionLabel;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @thirdPartyLicenses.
  ///
  /// In en, this message translates to:
  /// **'Third Party Licences'**
  String get thirdPartyLicenses;

  /// No description provided for @thirdPartyLicensesDescription.
  ///
  /// In en, this message translates to:
  /// **'View third-party dependency licenses'**
  String get thirdPartyLicensesDescription;

  /// No description provided for @groupingModeBasicDescription.
  ///
  /// In en, this message translates to:
  /// **'Prioritizes basic size grouping for higher speed and fewer splits.'**
  String get groupingModeBasicDescription;

  /// No description provided for @groupingModeBalancedDescription.
  ///
  /// In en, this message translates to:
  /// **'Balances accuracy and group count. Recommended as the default.'**
  String get groupingModeBalancedDescription;

  /// No description provided for @groupingModeStrictDescription.
  ///
  /// In en, this message translates to:
  /// **'More aggressively distinguishes layout differences. Best for documents with varied page structures.'**
  String get groupingModeStrictDescription;

  /// No description provided for @askEveryTime.
  ///
  /// In en, this message translates to:
  /// **'Ask Every Time'**
  String get askEveryTime;

  /// No description provided for @saveDirectly.
  ///
  /// In en, this message translates to:
  /// **'Save Directly'**
  String get saveDirectly;

  /// No description provided for @shareDirectly.
  ///
  /// In en, this message translates to:
  /// **'Share Directly'**
  String get shareDirectly;

  /// No description provided for @askEveryTimeDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask whether to save or share every time you export.'**
  String get askEveryTimeDescription;

  /// No description provided for @saveDirectlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Go straight to the save flow using the system document picker.'**
  String get saveDirectlyDescription;

  /// No description provided for @shareDirectlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Export directly to a temporary file and open the system share sheet.'**
  String get shareDirectlyDescription;

  /// No description provided for @loadingPdf.
  ///
  /// In en, this message translates to:
  /// **'Loading PDF...'**
  String get loadingPdf;

  /// No description provided for @recalculatingCurrentAutoCrop.
  ///
  /// In en, this message translates to:
  /// **'Recalculating auto crop for the current group...'**
  String get recalculatingCurrentAutoCrop;

  /// No description provided for @recalculatingAllAutoCrop.
  ///
  /// In en, this message translates to:
  /// **'Recalculating auto crop for all groups...'**
  String get recalculatingAllAutoCrop;

  /// No description provided for @regrouping.
  ///
  /// In en, this message translates to:
  /// **'Regrouping...'**
  String get regrouping;

  /// No description provided for @cannotMergeDifferentSizes.
  ///
  /// In en, this message translates to:
  /// **'Cannot merge groups with different page sizes.'**
  String get cannotMergeDifferentSizes;

  /// No description provided for @mergingGroups.
  ///
  /// In en, this message translates to:
  /// **'Merging groups...'**
  String get mergingGroups;

  /// No description provided for @creatingGroup.
  ///
  /// In en, this message translates to:
  /// **'Creating group...'**
  String get creatingGroup;

  /// No description provided for @preparingExport.
  ///
  /// In en, this message translates to:
  /// **'Preparing export...'**
  String get preparingExport;

  /// No description provided for @mixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get mixed;

  /// No description provided for @even.
  ///
  /// In en, this message translates to:
  /// **'Even'**
  String get even;

  /// No description provided for @odd.
  ///
  /// In en, this message translates to:
  /// **'Odd'**
  String get odd;

  /// No description provided for @mixedLayout.
  ///
  /// In en, this message translates to:
  /// **'Mixed Layout'**
  String get mixedLayout;

  /// No description provided for @anomalyPage.
  ///
  /// In en, this message translates to:
  /// **'Anomalous Page'**
  String get anomalyPage;

  /// No description provided for @outlierSuffix.
  ///
  /// In en, this message translates to:
  /// **'Outlier'**
  String get outlierSuffix;

  /// No description provided for @manualSinglePage.
  ///
  /// In en, this message translates to:
  /// **'Manual Single Page'**
  String get manualSinglePage;

  /// No description provided for @manualMixedGroup.
  ///
  /// In en, this message translates to:
  /// **'Manual Mixed Group'**
  String get manualMixedGroup;

  /// No description provided for @manualGroup.
  ///
  /// In en, this message translates to:
  /// **'Manual Group'**
  String get manualGroup;

  /// No description provided for @writingSelectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Writing to the selected location...'**
  String get writingSelectedLocation;

  /// No description provided for @readingSourceFile.
  ///
  /// In en, this message translates to:
  /// **'Reading source file...'**
  String get readingSourceFile;

  /// No description provided for @generatingExportFile.
  ///
  /// In en, this message translates to:
  /// **'Generating export file...'**
  String get generatingExportFile;

  /// No description provided for @writingToDisk.
  ///
  /// In en, this message translates to:
  /// **'Writing to disk...'**
  String get writingToDisk;

  /// No description provided for @blankPage.
  ///
  /// In en, this message translates to:
  /// **'Blank Page'**
  String get blankPage;

  /// No description provided for @heavyContentPage.
  ///
  /// In en, this message translates to:
  /// **'Dense Content Page'**
  String get heavyContentPage;

  /// No description provided for @titlePage.
  ///
  /// In en, this message translates to:
  /// **'Title Page'**
  String get titlePage;

  /// No description provided for @headerProminent.
  ///
  /// In en, this message translates to:
  /// **'Prominent Header'**
  String get headerProminent;

  /// No description provided for @footerProminent.
  ///
  /// In en, this message translates to:
  /// **'Prominent Footer'**
  String get footerProminent;

  /// No description provided for @bodyPage.
  ///
  /// In en, this message translates to:
  /// **'Body Page'**
  String get bodyPage;

  /// No description provided for @perPageGroupingReason.
  ///
  /// In en, this message translates to:
  /// **'Precise per-page mode: this page is detected on its own ({width} x {height})'**
  String perPageGroupingReason(int width, int height);

  /// No description provided for @batchScanningDirectory.
  ///
  /// In en, this message translates to:
  /// **'Scanning folder: {path}'**
  String batchScanningDirectory(String path);

  /// No description provided for @batchNoPdfFound.
  ///
  /// In en, this message translates to:
  /// **'No PDF files were found in: {path}'**
  String batchNoPdfFound(String path);

  /// No description provided for @batchProcessingFile.
  ///
  /// In en, this message translates to:
  /// **'Processing file {current} / {total}: {fileName}'**
  String batchProcessingFile(int current, int total, String fileName);

  /// No description provided for @batchCompleted.
  ///
  /// In en, this message translates to:
  /// **'Batch crop finished. {successCount} succeeded, {failedCount} failed.'**
  String batchCompleted(int successCount, int failedCount);

  /// No description provided for @batchFailedWithDetails.
  ///
  /// In en, this message translates to:
  /// **'Batch crop failed: {summary}'**
  String batchFailedWithDetails(String summary);

  /// No description provided for @batchPartialFailureSummary.
  ///
  /// In en, this message translates to:
  /// **'Batch crop finished. {successCount} succeeded, {failedCount} failed.\n{details}'**
  String batchPartialFailureSummary(
    int successCount,
    int failedCount,
    String details,
  );

  /// No description provided for @passwordRequiredForPdf.
  ///
  /// In en, this message translates to:
  /// **'Enter the password for \"{fileName}\".'**
  String passwordRequiredForPdf(String fileName);

  /// No description provided for @batchPasswordPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter password for \"{fileName}\"'**
  String batchPasswordPromptTitle(String fileName);

  /// No description provided for @notPdfInLaunchArgs.
  ///
  /// In en, this message translates to:
  /// **'The launch argument is not a PDF: {path}'**
  String notPdfInLaunchArgs(String path);

  /// No description provided for @externalPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to receive external PDF: {error}'**
  String externalPdfFailed(String error);

  /// No description provided for @externalPdfOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open external PDF: {error}'**
  String externalPdfOpenFailed(String error);

  /// No description provided for @exportFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailedWithError(String error);

  /// No description provided for @previewPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {pageNumber}'**
  String previewPageLabel(int pageNumber);

  /// No description provided for @pageCountWithCurrent.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String pageCountWithCurrent(int current, int total);

  /// No description provided for @totalPageCount.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{1 page} other{{total} pages}} total'**
  String totalPageCount(int total);

  /// No description provided for @summaryText.
  ///
  /// In en, this message translates to:
  /// **'{pageCount} pages, {clusterCount} groups, excluded {excludedText}, filter {filterText}'**
  String summaryText(
    int pageCount,
    int clusterCount,
    String excludedText,
    String filterText,
  );

  /// No description provided for @excludedPagesLabel.
  ///
  /// In en, this message translates to:
  /// **'pages {ranges}'**
  String excludedPagesLabel(String ranges);

  /// No description provided for @regroupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to regroup: {error}'**
  String regroupFailed(String error);

  /// No description provided for @mergeFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to merge groups: {error}'**
  String mergeFailed(String error);

  /// No description provided for @totalPagesHelper.
  ///
  /// In en, this message translates to:
  /// **'Total pages: {pageCount}'**
  String totalPagesHelper(int pageCount);

  /// No description provided for @createGroupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create group: {error}'**
  String createGroupFailed(String error);

  /// No description provided for @pageOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Page number out of range. Enter a number between 1 and {pageCount}.'**
  String pageOutOfRange(int pageCount);

  /// No description provided for @locatePageFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to locate page: {error}'**
  String locatePageFailed(String error);

  /// No description provided for @cropBoxTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop Box #{index}'**
  String cropBoxTitle(int index);

  /// No description provided for @pixelLeft.
  ///
  /// In en, this message translates to:
  /// **'Left {value} px'**
  String pixelLeft(String value);

  /// No description provided for @pixelTop.
  ///
  /// In en, this message translates to:
  /// **'Top {value} px'**
  String pixelTop(String value);

  /// No description provided for @pixelRight.
  ///
  /// In en, this message translates to:
  /// **'Right {value} px'**
  String pixelRight(String value);

  /// No description provided for @pixelBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom {value} px'**
  String pixelBottom(String value);

  /// No description provided for @pixelSize.
  ///
  /// In en, this message translates to:
  /// **'Width {width} px  Height {height} px'**
  String pixelSize(String width, String height);

  /// No description provided for @aspectRatioFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to set aspect ratio: {error}'**
  String aspectRatioFailed(String error);

  /// No description provided for @invalidPageFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid page format: {part}'**
  String invalidPageFormat(String part);

  /// No description provided for @invalidPercentFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid filter percentage: {text}'**
  String invalidPercentFormat(String text);

  /// No description provided for @edgeFilterSummary.
  ///
  /// In en, this message translates to:
  /// **'L{left} T{top} R{right} B{bottom}'**
  String edgeFilterSummary(
    String left,
    String top,
    String right,
    String bottom,
  );

  /// No description provided for @croppedFileName.
  ///
  /// In en, this message translates to:
  /// **'{baseName}_cropped.pdf'**
  String croppedFileName(String baseName);

  /// No description provided for @revealFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to reveal file: {error}'**
  String revealFileFailed(String error);

  /// No description provided for @openPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open PDF: {error}'**
  String openPdfFailed(String error);

  /// No description provided for @pageCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String pageCountLabel(int count);

  /// No description provided for @clearCacheFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear cache: {error}'**
  String clearCacheFailed(String error);

  /// No description provided for @clusterTitle.
  ///
  /// In en, this message translates to:
  /// **'{parity} · {layout} ({pageCount, plural, =1{1 page} other{{pageCount} pages}}) [{samplePages}{suffix}]'**
  String clusterTitle(
    String parity,
    String layout,
    int pageCount,
    String samplePages,
    String suffix,
  );

  /// No description provided for @processingPage.
  ///
  /// In en, this message translates to:
  /// **'Processing page {current} / {total}...'**
  String processingPage(int current, int total);

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No cache found to clear.} =1{Cleared 1 cached item.} other{Cleared {count} cached items.}}'**
  String cacheCleared(int count);

  /// Grouping details line: parity label.
  ///
  /// In en, this message translates to:
  /// **'Parity: {parity}'**
  String reasonParity(String parity);

  /// Grouping details line: page size bucket.
  ///
  /// In en, this message translates to:
  /// **'Size bucket: {width} x {height}'**
  String reasonSizeBucket(int width, int height);

  /// Grouping details line: layout label.
  ///
  /// In en, this message translates to:
  /// **'Layout label: {layout}'**
  String reasonLayout(String layout);

  /// Grouping details line: page count.
  ///
  /// In en, this message translates to:
  /// **'Pages: {pageCount}'**
  String reasonPageCount(int pageCount);

  /// Grouping details line: smart refinement applied.
  ///
  /// In en, this message translates to:
  /// **'Refinement: smart layout fingerprint split'**
  String get reasonSmartSplit;

  /// Grouping details line: size grouping only.
  ///
  /// In en, this message translates to:
  /// **'Refinement: basic size grouping only'**
  String get reasonBasicOnly;

  /// Grouping details line: group split out as an outlier.
  ///
  /// In en, this message translates to:
  /// **'Note: this group was automatically split out as an outlier page'**
  String get reasonOutlierNote;

  /// Grouping details line: manually created group.
  ///
  /// In en, this message translates to:
  /// **'Refinement: manually created group'**
  String get reasonManualSplit;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
