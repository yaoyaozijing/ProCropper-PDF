// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'ProCropper PDF';

  @override
  String get settings => '设置';

  @override
  String get themeSettings => '主题设置';

  @override
  String get appearanceSettings => '外观设置';

  @override
  String get tips => '提示';

  @override
  String get processing => '正在处理';

  @override
  String get processingTask => '正在处理任务...';

  @override
  String get cropPdf => '裁切 PDF';

  @override
  String get batchCrop => '批量裁边';

  @override
  String get perPageCrop => '逐页精准裁边';

  @override
  String get perPageCropTooltip => '每页单独以高分辨率检测裁边，最精准，适合版式不统一的文档';

  @override
  String get perPageLayout => '逐页';

  @override
  String get perPageModeLabel => '逐页精准';

  @override
  String get perPageModeDescription => '每页单独成组并以高分辨率检测裁边；开启后忽略下方的分组选项';

  @override
  String get perPageDetecting => '正在逐页检测裁边...';

  @override
  String get batchCropUnsupported => '当前平台暂不支持批量裁边。';

  @override
  String get batchCropDialogTitle => '批量裁边';

  @override
  String get batchCropDialogDescription => '选择输入和输出目录，并配置本次批量裁边任务。';

  @override
  String get batchCropPathSection => '路径';

  @override
  String get batchCropOptionsSection => '选项';

  @override
  String get batchCropRecursive => '支持递归子目录，并保持目录结构导出';

  @override
  String get batchCropRecursiveDescription => '开启后会递归扫描子目录，并按原有相对路径导出裁边后的 PDF。';

  @override
  String get useOriginalFileNameForExport => '导出时使用原文件名';

  @override
  String get useOriginalFileNameForExportDescription =>
      '开启后，导出文件会直接使用原 PDF 文件名，不再自动追加“裁边后”后缀。';

  @override
  String get selectBatchInputDirectory => '选择待处理目录';

  @override
  String get selectBatchOutputDirectory => '选择导出目录';

  @override
  String get batchPathNotSelected => '未选择';

  @override
  String get chooseFolder => '选择文件夹';

  @override
  String get changeFolder => '更改文件夹';

  @override
  String get startBatchCrop => '开始批量裁边';

  @override
  String get batching => '批量处理中';

  @override
  String get batchPreparing => '正在准备批量裁边任务...';

  @override
  String get batchFailedToReadSourceFile => '读取源文件失败';

  @override
  String get releaseToImportPdf => '松开即可导入 PDF';

  @override
  String get dropPdfToOpen => '把 PDF 文件拖到这个区域，松开后会直接进入编辑页。';

  @override
  String get pickOrDropPdf => '点击选择 PDF，或直接把 PDF 文件拖到这个区域开始编辑。';

  @override
  String get pickPdfOnly => '点击选择 PDF 开始编辑。';

  @override
  String get openPdfFailedPrefix => '打开 PDF 失败：';

  @override
  String get passwordProtectedPdf => '受密码保护的 PDF';

  @override
  String get pdfPassword => '密码';

  @override
  String get wrongPdfPassword => '密码错误，请重试。';

  @override
  String get passwordRequiredToOpenPdf => '该 PDF 需要密码才能打开。';

  @override
  String get batchPasswordSkipped => '已取消输入密码，跳过该文件。';

  @override
  String get pleaseDropPdf => '请拖入一个 PDF 文件。';

  @override
  String get close => '关闭';

  @override
  String get cancel => '取消';

  @override
  String get apply => '应用';

  @override
  String get save => '保存';

  @override
  String get share => '分享';

  @override
  String get export => '导出';

  @override
  String get open => '打开';

  @override
  String get reopenPdf => '重新打开 PDF';

  @override
  String get openPdf => '打开 PDF';

  @override
  String get revealFile => '定位文件';

  @override
  String get exportCompleted => '导出完成';

  @override
  String get exportFailed => '导出失败';

  @override
  String get exportingInBackground => '正在后台导出';

  @override
  String get exportShareOpened => '分享窗口已打开。';

  @override
  String get chooseExportMethodTitle => '导出 PDF';

  @override
  String get chooseExportMethodDescription =>
      '请选择导出方式。保存会写入你选择的位置，分享会先导出再打开系统分享窗口。';

  @override
  String get doNotAskAgain => '请勿询问';

  @override
  String get rememberExportChoice => '之后默认使用本次选择的导出方式。';

  @override
  String get saveCroppedPdf => '保存裁边后的 PDF';

  @override
  String get clusterPanelOpen => '打开分组面板';

  @override
  String get collapseClusterPanel => '收起分组栏';

  @override
  String get expandClusterPanel => '展开分组栏';

  @override
  String get collapseToolbar => '收起工具栏';

  @override
  String get expandToolbar => '展开工具栏';

  @override
  String get toolMenu => '工具菜单';

  @override
  String get toolSection => '工具';

  @override
  String get cropPreview => '裁切预览';

  @override
  String get previousPage => '上一页';

  @override
  String get nextPage => '下一页';

  @override
  String get pageNumber => '页码';

  @override
  String get zoomOut => '缩小';

  @override
  String get zoomIn => '放大';

  @override
  String get recalculateCurrent => '计算当前';

  @override
  String get recalculateAll => '计算全部';

  @override
  String get addCropRect => '添加裁剪框';

  @override
  String get removeCurrentRect => '移除当前框';

  @override
  String get splitHorizontal => '水平拆分';

  @override
  String get splitVertical => '垂直拆分';

  @override
  String get expandToFullPage => '扩展到全页面';

  @override
  String get copyPreset => '复制方案';

  @override
  String get pastePreset => '粘贴方案';

  @override
  String get applyToAll => '应用到全部';

  @override
  String get applyToEven => '应用到偶数';

  @override
  String get applyToOdd => '应用到奇数';

  @override
  String get noExcludedPages => '无';

  @override
  String get locatePageHint => '输入页码定位分组';

  @override
  String get confirmLocate => '确认定位';

  @override
  String get locate => '定位';

  @override
  String get collapse => '收起';

  @override
  String get reset => '重置';

  @override
  String get merge => '合并';

  @override
  String get create => '新建';

  @override
  String get regroupSettings => '重新分组设置';

  @override
  String get separateOddEven => '区分奇偶页';

  @override
  String get separateOddEvenDescription => '关闭后，奇偶页会按尺寸合并到同一类分组。';

  @override
  String get smartGroupingLevel => '智能分组等级';

  @override
  String get edgeFilterPercentage => '四边过滤百分比';

  @override
  String get edgeFilterDescription => '会先忽略页面四周对应比例的区域，再进行分组分析和自动识别。';

  @override
  String get ignoreHeaderFooter => '忽略页眉页脚';

  @override
  String get ignoreSideMarks => '忽略侧边标记';

  @override
  String get gentleFilter => '温和过滤';

  @override
  String get leftPercent => '左 %';

  @override
  String get topPercent => '上 %';

  @override
  String get rightPercent => '右 %';

  @override
  String get bottomPercent => '下 %';

  @override
  String get excludedPages => '排除页码';

  @override
  String get pageRangeExample => '例如：1, 3, 5-8';

  @override
  String get excludedPagesDescription => '这些页面不会参与自动分组与预览生成。';

  @override
  String get createGroupTitle => '新建分组';

  @override
  String get createGroupDescription => '输入要归入新分组的页码。创建后，这些页会自动从其它分组中移除。';

  @override
  String get createGroupAction => '创建分组';

  @override
  String get invalidPageSelection => '请输入有效页码。';

  @override
  String get pageNotFoundInAnyGroup => '没有在任何分组中找到该页。';

  @override
  String get lockAspectRatio => '锁定纵横比';

  @override
  String get lockAspectRatioDescription => '拖动当前裁剪框时保持指定的长宽比例。';

  @override
  String get width => '宽';

  @override
  String get height => '高';

  @override
  String get aspectRatioPositive => '宽和高都必须大于 0。';

  @override
  String get groupingLevelBasic => '基础';

  @override
  String get groupingLevelBalanced => '平衡';

  @override
  String get groupingLevelStrict => '严格';

  @override
  String get revealFileUnsupported => '当前平台暂不支持定位导出文件。';

  @override
  String get openPdfUnsupported => '当前平台暂不支持自动打开 PDF。';

  @override
  String get outlierPage => '离群页';

  @override
  String get darkMode => '深色';

  @override
  String get lightMode => '浅色';

  @override
  String get systemMode => '跟随系统';

  @override
  String get language => '语言';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get english => '英语';

  @override
  String get japanese => '日语';

  @override
  String get languageSettingsDescription => '默认跟随系统，也可以在应用内固定为中文或英文。';

  @override
  String get appearance => '外观';

  @override
  String get themeColors => '主题色';

  @override
  String get oledOptimization => 'OLED 优化';

  @override
  String get enableOledOptimization => 'OLED 优化';

  @override
  String get oledOnlyInDark => '仅在深色主题下生效';

  @override
  String get oledConfigurableOnlyInDark => '当前仅在深色主题下可配置';

  @override
  String get enableEInkOptimization => 'E-ink 优化';

  @override
  String get eInkOnlyInLight => '仅在浅色主题下生效，会关闭动画并切换为白底黑色主题。';

  @override
  String get eInkConfigurableOnlyInLight => '当前仅在浅色主题下可配置';

  @override
  String get jade => '玉石绿';

  @override
  String get amber => '琥珀金';

  @override
  String get ocean => '海湾蓝';

  @override
  String get coral => '珊瑚橙';

  @override
  String get ruby => '石榴红';

  @override
  String get graphite => '石墨灰';

  @override
  String get documents => '文档';

  @override
  String get defaultGroupingMode => '默认分组模式';

  @override
  String get defaultGroupingModeDescription => '打开 PDF 时默认使用这个智能分组等级。';

  @override
  String get defaultSeparateOddEvenForNewPdf => '默认区分奇偶页';

  @override
  String get defaultSeparateOddEvenForNewPdfDescription =>
      '新打开 PDF 或批量裁边时，默认按奇偶页拆分分组。';

  @override
  String get allowCropOutsidePage => '允许裁切框超出页面';

  @override
  String get allowCropOutsidePageDescription =>
      '开启后可将裁切框拖出页面范围，并允许缩小到页面周围出现留白。';

  @override
  String get scaleWithWindowResize => '窗口尺寸变化时跟随缩放';

  @override
  String get scaleWithWindowResizeDescription =>
      '开启后，窗口大小变化时页面预览会重新适配当前空间；关闭时保持当前尺寸锁定。';

  @override
  String get defaultExportMode => '默认导出方式';

  @override
  String get defaultExportModeDescription => '用于安卓导出。可选择每次询问，或直接保存、直接分享。';

  @override
  String get clearCache => '清理缓存';

  @override
  String get clearCacheDescription => '清除应用临时目录中的导出缓存和残留文件。';

  @override
  String get about => '关于';

  @override
  String get versionLabel => 'ProCropper PDF 版本';

  @override
  String get loading => '读取中...';

  @override
  String get thirdPartyLicenses => 'Third Party Licences';

  @override
  String get thirdPartyLicensesDescription => '查看第三方依赖许可信息';

  @override
  String get groupingModeBasicDescription => '优先按基础尺寸分组，速度更快，细分更少。';

  @override
  String get groupingModeBalancedDescription => '在准确度和分组数量之间保持平衡，适合作为默认模式。';

  @override
  String get groupingModeStrictDescription => '更积极地区分版式差异，适合页面结构变化较多的文档。';

  @override
  String get askEveryTime => '每次询问';

  @override
  String get saveDirectly => '直接保存';

  @override
  String get shareDirectly => '直接分享';

  @override
  String get askEveryTimeDescription => '每次导出时都先选择保存还是分享。';

  @override
  String get saveDirectlyDescription => '直接进入保存流程，使用系统文档选择器。';

  @override
  String get shareDirectlyDescription => '直接导出到临时文件，并打开系统分享窗口。';

  @override
  String get loadingPdf => '正在加载 PDF...';

  @override
  String get recalculatingCurrentAutoCrop => '正在重新计算当前分组的自动裁边...';

  @override
  String get recalculatingAllAutoCrop => '正在重新计算全部分组的自动裁边...';

  @override
  String get regrouping => '正在重新分组...';

  @override
  String get cannotMergeDifferentSizes => '不能合并不同页面尺寸的分组。';

  @override
  String get mergingGroups => '正在合并分组...';

  @override
  String get creatingGroup => '正在新建分组...';

  @override
  String get preparingExport => '正在准备导出...';

  @override
  String get mixed => '混合';

  @override
  String get even => '偶数';

  @override
  String get odd => '奇数';

  @override
  String get mixedLayout => '混合版式';

  @override
  String get anomalyPage => '异常页';

  @override
  String get outlierSuffix => '离群';

  @override
  String get manualSinglePage => '手动单页';

  @override
  String get manualMixedGroup => '手动混合组';

  @override
  String get manualGroup => '手动分组';

  @override
  String get writingSelectedLocation => '正在写入所选位置...';

  @override
  String get readingSourceFile => '正在读取源文件...';

  @override
  String get generatingExportFile => '正在生成导出文件...';

  @override
  String get writingToDisk => '正在写入磁盘...';

  @override
  String get blankPage => '空白页';

  @override
  String get heavyContentPage => '重内容页';

  @override
  String get titlePage => '标题页';

  @override
  String get headerProminent => '页眉明显';

  @override
  String get footerProminent => '页脚明显';

  @override
  String get bodyPage => '正文页';

  @override
  String perPageGroupingReason(int width, int height) {
    return '逐页精准模式：本页单独检测裁边（$width x $height）';
  }

  @override
  String batchScanningDirectory(String path) {
    return '正在扫描目录：$path';
  }

  @override
  String batchNoPdfFound(String path) {
    return '所选目录中没有 PDF 文件：$path';
  }

  @override
  String batchProcessingFile(int current, int total, String fileName) {
    return '正在处理第 $current / $total 个文件：$fileName';
  }

  @override
  String batchCompleted(int successCount, int failedCount) {
    return '批量裁边完成，成功 $successCount 个，失败 $failedCount 个。';
  }

  @override
  String batchFailedWithDetails(String summary) {
    return '批量裁边失败：$summary';
  }

  @override
  String batchPartialFailureSummary(
    int successCount,
    int failedCount,
    String details,
  ) {
    return '批量裁边完成，成功 $successCount 个，失败 $failedCount 个。\n$details';
  }

  @override
  String passwordRequiredForPdf(String fileName) {
    return '请输入“$fileName”的密码。';
  }

  @override
  String batchPasswordPromptTitle(String fileName) {
    return '请输入“$fileName”的密码';
  }

  @override
  String notPdfInLaunchArgs(String path) {
    return '启动参数中的文件不是 PDF：$path';
  }

  @override
  String externalPdfFailed(String error) {
    return '接收外部 PDF 失败：$error';
  }

  @override
  String externalPdfOpenFailed(String error) {
    return '打开外部 PDF 失败：$error';
  }

  @override
  String exportFailedWithError(String error) {
    return '导出失败：$error';
  }

  @override
  String previewPageLabel(int pageNumber) {
    return '第 $pageNumber 页';
  }

  @override
  String pageCountWithCurrent(int current, int total) {
    return '$current / $total';
  }

  @override
  String totalPageCount(int total) {
    return '共 $total 页';
  }

  @override
  String summaryText(
    int pageCount,
    int clusterCount,
    String excludedText,
    String filterText,
  ) {
    return '共 $pageCount 页，$clusterCount 个分组，排除$excludedText，过滤 $filterText';
  }

  @override
  String excludedPagesLabel(String ranges) {
    return '第 $ranges 页';
  }

  @override
  String regroupFailed(String error) {
    return '重新分组失败：$error';
  }

  @override
  String mergeFailed(String error) {
    return '合并分组失败：$error';
  }

  @override
  String totalPagesHelper(int pageCount) {
    return '总页数：$pageCount 页';
  }

  @override
  String createGroupFailed(String error) {
    return '新建分组失败：$error';
  }

  @override
  String pageOutOfRange(int pageCount) {
    return '页码超出范围，请输入 1 到 $pageCount 之间的数字。';
  }

  @override
  String locatePageFailed(String error) {
    return '查找页面失败：$error';
  }

  @override
  String cropBoxTitle(int index) {
    return '裁剪框 #$index';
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
    return '宽 $width px  高 $height px';
  }

  @override
  String aspectRatioFailed(String error) {
    return '设置纵横比失败：$error';
  }

  @override
  String invalidPageFormat(String part) {
    return '页码格式不正确：$part';
  }

  @override
  String invalidPercentFormat(String text) {
    return '过滤百分比格式不正确：$text';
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
    return '${baseName}_裁边后.pdf';
  }

  @override
  String revealFileFailed(String error) {
    return '定位文件失败：$error';
  }

  @override
  String openPdfFailed(String error) {
    return '打开 PDF 失败：$error';
  }

  @override
  String pageCountLabel(int count) {
    return '共 $count 页';
  }

  @override
  String clearCacheFailed(String error) {
    return '清理缓存失败：$error';
  }

  @override
  String clusterTitle(
    String parity,
    String layout,
    int pageCount,
    String samplePages,
    String suffix,
  ) {
    return '$parity · $layout（$pageCount页）[$samplePages$suffix]';
  }

  @override
  String processingPage(int current, int total) {
    return '正在处理第 $current / $total 页...';
  }

  @override
  String cacheCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已清理 $count 项缓存。',
      zero: '没有发现可清理的缓存。',
    );
    return '$_temp0';
  }

  @override
  String reasonParity(String parity) {
    return '奇偶标签：$parity';
  }

  @override
  String reasonSizeBucket(int width, int height) {
    return '尺寸桶：$width x $height';
  }

  @override
  String reasonLayout(String layout) {
    return '版式标签：$layout';
  }

  @override
  String reasonPageCount(int pageCount) {
    return '页数：$pageCount';
  }

  @override
  String get reasonSmartSplit => '细分方式：版式指纹智能细分';

  @override
  String get reasonBasicOnly => '细分方式：仅基础尺寸分组';

  @override
  String get reasonOutlierNote => '特殊说明：该组由离群页自动拆出';

  @override
  String get reasonManualSplit => '细分方式：手动创建分组';
}
