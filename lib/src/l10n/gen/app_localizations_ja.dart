// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'ProCropper PDF';

  @override
  String get settings => '設定';

  @override
  String get themeSettings => 'テーマ設定';

  @override
  String get appearanceSettings => '外観設定';

  @override
  String get tips => 'ヒント';

  @override
  String get processing => '処理中';

  @override
  String get processingTask => 'タスクを処理しています...';

  @override
  String get cropPdf => 'PDFをトリミング';

  @override
  String get batchCrop => '一括トリミング';

  @override
  String get perPageCrop => 'ページ単位の精密トリミング';

  @override
  String get perPageCropTooltip =>
      '各ページを個別に高解像度で検出します。最も精密で、レイアウトが不揃いな文書に適しています';

  @override
  String get perPageLayout => 'ページ単位';

  @override
  String get perPageModeLabel => 'ページ単位（精密）';

  @override
  String get perPageModeDescription =>
      '各ページを個別のグループにして高解像度で検出します。オンにすると以下のグループ設定は無視されます';

  @override
  String get perPageDetecting => 'ページごとにトリミングを検出中...';

  @override
  String get batchCropUnsupported => 'このプラットフォームでは一括トリミングを利用できません。';

  @override
  String get batchCropDialogTitle => '一括トリミング';

  @override
  String get batchCropDialogDescription =>
      '入力フォルダーと出力フォルダーを選択し、今回の一括トリミング設定を行います。';

  @override
  String get batchCropPathSection => 'フォルダー';

  @override
  String get batchCropOptionsSection => 'オプション';

  @override
  String get batchCropRecursive => 'サブフォルダーを再帰的に含め、フォルダー構成を維持して書き出す';

  @override
  String get batchCropRecursiveDescription =>
      '有効にするとサブフォルダーも再帰的に走査し、トリミング後の PDF を元の相対パス構成のまま書き出します。';

  @override
  String get useOriginalFileNameForExport => '書き出し時に元のファイル名を使う';

  @override
  String get useOriginalFileNameForExportDescription =>
      '有効にすると、書き出しファイルは元の PDF ファイル名をそのまま使い、トリミング後の接尾辞を追加しません。';

  @override
  String get selectBatchInputDirectory => '入力フォルダーを選択';

  @override
  String get selectBatchOutputDirectory => '出力フォルダーを選択';

  @override
  String get batchPathNotSelected => '未選択';

  @override
  String get chooseFolder => 'フォルダーを選択';

  @override
  String get changeFolder => 'フォルダーを変更';

  @override
  String get startBatchCrop => '一括トリミング開始';

  @override
  String get batching => '一括処理中';

  @override
  String get batchPreparing => '一括トリミングの準備中...';

  @override
  String get batchFailedToReadSourceFile => '元ファイルの読み込みに失敗しました';

  @override
  String get releaseToImportPdf => 'ドロップして PDF を取り込む';

  @override
  String get dropPdfToOpen => 'この領域に PDF ファイルをドロップすると、直接エディターで開きます。';

  @override
  String get pickOrDropPdf => 'PDF を選択するか、この領域にドラッグして編集を開始します。';

  @override
  String get pickPdfOnly => 'PDF を選択して編集を開始します。';

  @override
  String get openPdfFailedPrefix => 'PDF を開けませんでした: ';

  @override
  String get passwordProtectedPdf => 'パスワード保護された PDF';

  @override
  String get pdfPassword => 'パスワード';

  @override
  String get wrongPdfPassword => 'パスワードが正しくありません。再試行してください。';

  @override
  String get passwordRequiredToOpenPdf => 'この PDF を開くにはパスワードが必要です。';

  @override
  String get batchPasswordSkipped => 'パスワード入力がキャンセルされたため、このファイルをスキップしました。';

  @override
  String get pleaseDropPdf => 'PDF ファイルをドロップしてください。';

  @override
  String get close => '閉じる';

  @override
  String get cancel => 'キャンセル';

  @override
  String get apply => '適用';

  @override
  String get save => '保存';

  @override
  String get share => '共有';

  @override
  String get export => '書き出し';

  @override
  String get open => '開く';

  @override
  String get reopenPdf => 'PDF を再度開く';

  @override
  String get openPdf => 'PDF を開く';

  @override
  String get revealFile => 'ファイルを表示';

  @override
  String get exportCompleted => '書き出し完了';

  @override
  String get exportFailed => '書き出し失敗';

  @override
  String get exportingInBackground => 'バックグラウンドで書き出し中';

  @override
  String get exportShareOpened => '共有シートを開きました。';

  @override
  String get chooseExportMethodTitle => 'PDF を書き出し';

  @override
  String get chooseExportMethodDescription =>
      '書き出し方法を選択してください。保存は選択した場所に書き込み、共有は先に書き出してからシステム共有シートを開きます。';

  @override
  String get doNotAskAgain => '今後は確認しない';

  @override
  String get rememberExportChoice => '今後はこの書き出し方法を既定で使います。';

  @override
  String get saveCroppedPdf => 'トリミング後の PDF を保存';

  @override
  String get clusterPanelOpen => 'グループパネルを開く';

  @override
  String get collapseClusterPanel => 'グループパネルを折りたたむ';

  @override
  String get expandClusterPanel => 'グループパネルを展開';

  @override
  String get collapseToolbar => 'ツールバーを折りたたむ';

  @override
  String get expandToolbar => 'ツールバーを展開';

  @override
  String get toolMenu => 'ツールメニュー';

  @override
  String get toolSection => 'ツール';

  @override
  String get cropPreview => 'トリミングプレビュー';

  @override
  String get previousPage => '前のページ';

  @override
  String get nextPage => '次のページ';

  @override
  String get pageNumber => 'ページ番号';

  @override
  String get zoomOut => '縮小';

  @override
  String get zoomIn => '拡大';

  @override
  String get recalculateCurrent => '現在を再計算';

  @override
  String get recalculateAll => 'すべて再計算';

  @override
  String get addCropRect => 'トリミング枠を追加';

  @override
  String get removeCurrentRect => '現在の枠を削除';

  @override
  String get splitHorizontal => '横方向に分割';

  @override
  String get splitVertical => '縦方向に分割';

  @override
  String get expandToFullPage => 'ページ全体に広げる';

  @override
  String get copyPreset => 'プリセットをコピー';

  @override
  String get pastePreset => 'プリセットを貼り付け';

  @override
  String get applyToAll => 'すべてに適用';

  @override
  String get applyToEven => '偶数に適用';

  @override
  String get applyToOdd => '奇数に適用';

  @override
  String get noExcludedPages => 'なし';

  @override
  String get locatePageHint => 'ページ番号を入力してグループを探す';

  @override
  String get confirmLocate => '移動';

  @override
  String get locate => '検索';

  @override
  String get collapse => '折りたたむ';

  @override
  String get reset => 'リセット';

  @override
  String get merge => '結合';

  @override
  String get create => '作成';

  @override
  String get regroupSettings => '再グループ化設定';

  @override
  String get separateOddEven => '奇数・偶数ページを分ける';

  @override
  String get separateOddEvenDescription =>
      '無効にすると、奇数ページと偶数ページが同じサイズベースのグループにまとめられることがあります。';

  @override
  String get smartGroupingLevel => 'スマートグループ化レベル';

  @override
  String get edgeFilterPercentage => '四辺の除外率';

  @override
  String get edgeFilterDescription =>
      '指定した割合のページ周辺領域を先に無視してから、グループ分析と自動認識を行います。';

  @override
  String get ignoreHeaderFooter => 'ヘッダーとフッターを無視';

  @override
  String get ignoreSideMarks => '側面マークを無視';

  @override
  String get gentleFilter => '弱めのフィルター';

  @override
  String get leftPercent => '左 %';

  @override
  String get topPercent => '上 %';

  @override
  String get rightPercent => '右 %';

  @override
  String get bottomPercent => '下 %';

  @override
  String get excludedPages => '除外ページ';

  @override
  String get pageRangeExample => '例: 1, 3, 5-8';

  @override
  String get excludedPagesDescription => 'これらのページは自動グループ化とプレビュー生成の対象外になります。';

  @override
  String get createGroupTitle => 'グループを作成';

  @override
  String get createGroupDescription =>
      '新しいグループに入れるページ番号を入力してください。作成後、それらのページは他のグループから自動的に外されます。';

  @override
  String get createGroupAction => 'グループを作成';

  @override
  String get invalidPageSelection => '有効なページ番号を入力してください。';

  @override
  String get pageNotFoundInAnyGroup => 'そのページはどのグループにも見つかりませんでした。';

  @override
  String get lockAspectRatio => '縦横比を固定';

  @override
  String get lockAspectRatioDescription => '現在のトリミング枠をドラッグするときに指定した縦横比を維持します。';

  @override
  String get width => '幅';

  @override
  String get height => '高さ';

  @override
  String get aspectRatioPositive => '幅と高さはどちらも 0 より大きい必要があります。';

  @override
  String get groupingLevelBasic => '基本';

  @override
  String get groupingLevelBalanced => 'バランス';

  @override
  String get groupingLevelStrict => '厳格';

  @override
  String get revealFileUnsupported => 'このプラットフォームでは書き出したファイルの表示をサポートしていません。';

  @override
  String get openPdfUnsupported => 'このプラットフォームでは書き出した PDF の自動オープンをサポートしていません。';

  @override
  String get outlierPage => '外れ値ページ';

  @override
  String get darkMode => 'ダーク';

  @override
  String get lightMode => 'ライト';

  @override
  String get systemMode => 'システムに従う';

  @override
  String get language => '言語';

  @override
  String get simplifiedChinese => '簡体字中国語';

  @override
  String get english => '英語';

  @override
  String get japanese => '日本語';

  @override
  String get languageSettingsDescription =>
      '既定ではシステムに従いますが、アプリ内で中国語・英語・日本語に固定することもできます。';

  @override
  String get appearance => '外観';

  @override
  String get themeColors => 'テーマカラー';

  @override
  String get oledOptimization => 'OLED 最適化';

  @override
  String get enableOledOptimization => 'OLED 最適化';

  @override
  String get oledOnlyInDark => 'ダークテーマ時のみ有効です';

  @override
  String get oledConfigurableOnlyInDark => '現在はダークテーマ時のみ設定できます';

  @override
  String get enableEInkOptimization => 'E-Ink 最適化';

  @override
  String get eInkOnlyInLight =>
      'ライトテーマ時のみ有効です。アニメーションを無効にし、白背景と黒のアクセントに切り替えます。';

  @override
  String get eInkConfigurableOnlyInLight => '現在はライトテーマ時のみ設定できます';

  @override
  String get jade => 'ジェイド';

  @override
  String get amber => 'アンバー';

  @override
  String get ocean => 'オーシャン';

  @override
  String get coral => 'コーラル';

  @override
  String get ruby => 'ルビー';

  @override
  String get graphite => 'グラファイト';

  @override
  String get documents => '書類';

  @override
  String get defaultGroupingMode => '既定のグループ化モード';

  @override
  String get defaultGroupingModeDescription => 'PDF を開くときに既定で使うスマートグループ化レベルです。';

  @override
  String get defaultSeparateOddEvenForNewPdf => '既定で奇数・偶数を分ける';

  @override
  String get defaultSeparateOddEvenForNewPdfDescription =>
      '新しく開く PDF や一括トリミングでは、既定で奇数ページと偶数ページを別グループにします。';

  @override
  String get allowCropOutsidePage => 'トリミング枠をページ外へ出せるようにする';

  @override
  String get allowCropOutsidePageDescription =>
      '有効にすると、トリミング枠をページ外までドラッグでき、ページ周囲に余白が見えるまで縮小できます。';

  @override
  String get scaleWithWindowResize => 'ウィンドウサイズ変更時に追従して拡大縮小';

  @override
  String get scaleWithWindowResizeDescription =>
      '有効にすると、ウィンドウサイズの変化に合わせてページプレビューを再フィットします。無効時は現在のサイズ固定を維持します。';

  @override
  String get defaultExportMode => '既定の書き出し方法';

  @override
  String get defaultExportModeDescription =>
      'Android の書き出しに使用します。毎回確認、直接保存、直接共有から選べます。';

  @override
  String get clearCache => 'キャッシュを消去';

  @override
  String get clearCacheDescription => 'アプリの一時ディレクトリにある書き出しキャッシュと残留ファイルを削除します。';

  @override
  String get about => '情報';

  @override
  String get versionLabel => 'ProCropper PDF バージョン';

  @override
  String get loading => '読み込み中...';

  @override
  String get thirdPartyLicenses => 'サードパーティライセンス';

  @override
  String get thirdPartyLicensesDescription => 'サードパーティ依存関係のライセンス情報を表示';

  @override
  String get groupingModeBasicDescription => '基本的なサイズグループ化を優先し、高速で分割数も少なめです。';

  @override
  String get groupingModeBalancedDescription =>
      '精度とグループ数のバランスが良く、既定モードに適しています。';

  @override
  String get groupingModeStrictDescription =>
      'レイアウト差をより積極的に区別します。ページ構造の変化が多い文書に適しています。';

  @override
  String get askEveryTime => '毎回確認';

  @override
  String get saveDirectly => '直接保存';

  @override
  String get shareDirectly => '直接共有';

  @override
  String get askEveryTimeDescription => '書き出すたびに保存するか共有するかを確認します。';

  @override
  String get saveDirectlyDescription => 'システムのドキュメント選択を使って直接保存します。';

  @override
  String get shareDirectlyDescription => '一時ファイルに直接書き出して、システム共有シートを開きます。';

  @override
  String get loadingPdf => 'PDF を読み込み中...';

  @override
  String get recalculatingCurrentAutoCrop => '現在のグループの自動トリミングを再計算しています...';

  @override
  String get recalculatingAllAutoCrop => 'すべてのグループの自動トリミングを再計算しています...';

  @override
  String get regrouping => '再グループ化しています...';

  @override
  String get cannotMergeDifferentSizes => 'ページサイズの異なるグループは結合できません。';

  @override
  String get mergingGroups => 'グループを結合しています...';

  @override
  String get creatingGroup => 'グループを作成しています...';

  @override
  String get preparingExport => '書き出しを準備しています...';

  @override
  String get mixed => '混合';

  @override
  String get even => '偶数';

  @override
  String get odd => '奇数';

  @override
  String get mixedLayout => '混合レイアウト';

  @override
  String get anomalyPage => '異常ページ';

  @override
  String get outlierSuffix => '外れ値';

  @override
  String get manualSinglePage => '手動単一ページ';

  @override
  String get manualMixedGroup => '手動混合グループ';

  @override
  String get manualGroup => '手動グループ';

  @override
  String get writingSelectedLocation => '選択した場所に書き込んでいます...';

  @override
  String get readingSourceFile => '元ファイルを読み込んでいます...';

  @override
  String get generatingExportFile => '書き出しファイルを生成しています...';

  @override
  String get writingToDisk => 'ディスクに書き込んでいます...';

  @override
  String get blankPage => '空白ページ';

  @override
  String get heavyContentPage => '高密度コンテンツページ';

  @override
  String get titlePage => '表紙ページ';

  @override
  String get headerProminent => 'ヘッダーが目立つ';

  @override
  String get footerProminent => 'フッターが目立つ';

  @override
  String get bodyPage => '本文ページ';

  @override
  String perPageGroupingReason(int width, int height) {
    return 'ページ単位の精密モード: このページを個別に検出（$width x $height）';
  }

  @override
  String batchScanningDirectory(String path) {
    return 'フォルダーをスキャンしています: $path';
  }

  @override
  String batchNoPdfFound(String path) {
    return '選択したフォルダーに PDF が見つかりません: $path';
  }

  @override
  String batchProcessingFile(int current, int total, String fileName) {
    return 'ファイル $current / $total を処理しています: $fileName';
  }

  @override
  String batchCompleted(int successCount, int failedCount) {
    return '一括トリミングが完了しました。成功 $successCount 件、失敗 $failedCount 件。';
  }

  @override
  String batchFailedWithDetails(String summary) {
    return '一括トリミングに失敗しました: $summary';
  }

  @override
  String batchPartialFailureSummary(
    int successCount,
    int failedCount,
    String details,
  ) {
    return '一括トリミングが完了しました。成功 $successCount 件、失敗 $failedCount 件。\n$details';
  }

  @override
  String passwordRequiredForPdf(String fileName) {
    return '\"$fileName\" のパスワードを入力してください。';
  }

  @override
  String batchPasswordPromptTitle(String fileName) {
    return '\"$fileName\" のパスワードを入力';
  }

  @override
  String notPdfInLaunchArgs(String path) {
    return '起動引数のファイルは PDF ではありません: $path';
  }

  @override
  String externalPdfFailed(String error) {
    return '外部 PDF の受信に失敗しました: $error';
  }

  @override
  String externalPdfOpenFailed(String error) {
    return '外部 PDF を開けませんでした: $error';
  }

  @override
  String exportFailedWithError(String error) {
    return '書き出しに失敗しました: $error';
  }

  @override
  String previewPageLabel(int pageNumber) {
    return '$pageNumber ページ';
  }

  @override
  String pageCountWithCurrent(int current, int total) {
    return '$current / $total';
  }

  @override
  String totalPageCount(int total) {
    return '全 $total ページ';
  }

  @override
  String summaryText(
    int pageCount,
    int clusterCount,
    String excludedText,
    String filterText,
  ) {
    return '全 $pageCount ページ、$clusterCount グループ、除外 $excludedText、フィルター $filterText';
  }

  @override
  String excludedPagesLabel(String ranges) {
    return '$ranges ページ';
  }

  @override
  String regroupFailed(String error) {
    return '再グループ化に失敗しました: $error';
  }

  @override
  String mergeFailed(String error) {
    return 'グループの結合に失敗しました: $error';
  }

  @override
  String totalPagesHelper(int pageCount) {
    return '総ページ数: $pageCount';
  }

  @override
  String createGroupFailed(String error) {
    return 'グループの作成に失敗しました: $error';
  }

  @override
  String pageOutOfRange(int pageCount) {
    return 'ページ番号が範囲外です。1 から $pageCount の間の数字を入力してください。';
  }

  @override
  String locatePageFailed(String error) {
    return 'ページの検索に失敗しました: $error';
  }

  @override
  String cropBoxTitle(int index) {
    return 'トリミング枠 #$index';
  }

  @override
  String pixelLeft(String value) {
    return '左 $value px';
  }

  @override
  String pixelTop(String value) {
    return '上 $value px';
  }

  @override
  String pixelRight(String value) {
    return '右 $value px';
  }

  @override
  String pixelBottom(String value) {
    return '下 $value px';
  }

  @override
  String pixelSize(String width, String height) {
    return '幅 $width px  高さ $height px';
  }

  @override
  String aspectRatioFailed(String error) {
    return '縦横比の設定に失敗しました: $error';
  }

  @override
  String invalidPageFormat(String part) {
    return 'ページ形式が正しくありません: $part';
  }

  @override
  String invalidPercentFormat(String text) {
    return 'フィルター率の形式が正しくありません: $text';
  }

  @override
  String edgeFilterSummary(
    String left,
    String top,
    String right,
    String bottom,
  ) {
    return '左$left 上$top 右$right 下$bottom';
  }

  @override
  String croppedFileName(String baseName) {
    return '${baseName}_トリミング後.pdf';
  }

  @override
  String revealFileFailed(String error) {
    return 'ファイルの表示に失敗しました: $error';
  }

  @override
  String openPdfFailed(String error) {
    return 'PDF を開けませんでした: $error';
  }

  @override
  String pageCountLabel(int count) {
    return '$count ページ';
  }

  @override
  String clearCacheFailed(String error) {
    return 'キャッシュの消去に失敗しました: $error';
  }

  @override
  String clusterTitle(
    String parity,
    String layout,
    int pageCount,
    String samplePages,
    String suffix,
  ) {
    return '$parity · $layout（$pageCountページ）[$samplePages$suffix]';
  }

  @override
  String processingPage(int current, int total) {
    return 'ページ $current / $total を処理しています...';
  }

  @override
  String cacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のキャッシュを消去しました。',
      zero: '消去できるキャッシュはありません。',
    );
    return '$_temp0';
  }

  @override
  String reasonParity(String parity) {
    return '奇偶ラベル: $parity';
  }

  @override
  String reasonSizeBucket(int width, int height) {
    return 'サイズバケット: $width x $height';
  }

  @override
  String reasonLayout(String layout) {
    return 'レイアウトラベル: $layout';
  }

  @override
  String reasonPageCount(int pageCount) {
    return 'ページ数: $pageCount';
  }

  @override
  String get reasonSmartSplit => '細分方法: レイアウト指紋によるスマート分割';

  @override
  String get reasonBasicOnly => '細分方法: 基本サイズのみでグループ化';

  @override
  String get reasonOutlierNote => '特記事項: このグループは外れ値ページとして自動的に分離されました';

  @override
  String get reasonManualSplit => '細分方法: 手動作成グループ';
}
