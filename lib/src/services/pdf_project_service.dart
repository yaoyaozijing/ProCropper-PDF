import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

import '../l10n/app_localizations.dart';
import '../models/cluster_settings.dart';
import '../models/crop_aspect_ratio_lock.dart';
import '../models/crop_rect.dart';
import '../models/page_cluster.dart';
import '../models/page_parity.dart';
import '../models/pdf_project.dart';
import 'auto_crop_service.dart';
import 'page_analysis_service.dart';
import 'page_clustering.dart';
import 'parallel_page_analysis.dart';
import 'preview_merge_service.dart';

class PdfProjectService {
  static const int _maxPreviewPages = 12;
  /// Long side of the render used for per-page auto crop detection, finer
  /// than the 900 px cluster previews.
  static const int perPageCropLongSide = 1600;

  /// Width of lazily loaded per-page previews (same as cluster previews).
  static const int _previewWidth = 900;

  /// Pages whose width and height each differ by at most this many points
  /// from a bucket's reference size share that size bucket.
  static const double _sizeTolerance = 20;

  AppLocalizations get _l10n => L10n.current;

  Future<PdfProject> open(
    String filePath, {
    ClusterSettings settings = const ClusterSettings(),
    PdfPasswordProvider? passwordProvider,
  }) async {
    String? resolvedPassword;
    final stopwatch = Stopwatch()..start();
    final document = await PdfDocument.openFile(
      filePath,
      passwordProvider: passwordProvider == null
          ? null
          : () async {
              resolvedPassword = await passwordProvider();
              return resolvedPassword;
            },
    );
    final fileName = filePath.split(RegExp(r'[\\/]')).last;
    _logTiming('openFile (${document.pages.length} pages)', stopwatch);
    final clusters = await buildClusters(
      document,
      settings: settings,
      filePath: filePath,
      password: resolvedPassword,
    );
    _logTiming('build clusters total', stopwatch);
    return PdfProject(
      filePath: filePath,
      fileName: fileName,
      document: document,
      clusters: clusters,
      pageCount: document.pages.length,
      settings: settings,
      password: resolvedPassword,
    );
  }

  /// [filePath] and [password] enable multi-core page analysis on platforms
  /// that support it; without them the serial pdfrx path is used.
  Future<List<PageCluster>> buildClusters(
    PdfDocument document, {
    required ClusterSettings settings,
    String? filePath,
    String? password,
  }) async {
    if (settings.perPage) {
      return _buildPerPageClusters(
        document,
        settings: settings,
        filePath: filePath,
        password: password,
      );
    }
    final stopwatch = Stopwatch()..start();
    // Size buckets: a page joins the first bucket of its parity whose
    // reference size (its first page) is within the tolerance in both width
    // and height, so near-identical sizes never straddle a rounding boundary.
    final coarseBuckets = <_ClusterSeedBucket>[];

    for (final page in document.pages) {
      if (settings.excludedPages.contains(page.pageNumber)) {
        continue;
      }
      final width = page.width;
      final height = page.height;
      final parityKey = settings.separateOddEven
          ? (page.pageNumber.isEven ? 'even' : 'odd')
          : 'all';
      final parity = settings.separateOddEven
          ? PageParity.ofPage(page.pageNumber)
          : PageParity.mixed;
      var bucket = coarseBuckets.where((candidate) {
        return candidate.id.startsWith('$parityKey-') &&
            (candidate.pageWidth - width).abs() <= _sizeTolerance &&
            (candidate.pageHeight - height).abs() <= _sizeTolerance;
      }).firstOrNull;
      if (bucket == null) {
        bucket = _ClusterSeedBucket(
          id: '$parityKey-${width.round()}x${height.round()}-${coarseBuckets.length}',
          parity: parity,
          layoutLabel: _l10n.mixedLayout,
          groupingReason: '',
          pageWidth: width,
          pageHeight: height,
        );
        coarseBuckets.add(bucket);
      }
      bucket.pages.add(page.pageNumber);
    }

    final analyzedPages = settings.smartGroupingLevel == SmartGroupingLevel.basic
        ? <int, PageAnalysis>{}
        : await _analyzePages(
            document,
            settings: settings,
            filePath: filePath,
            password: password,
          );
    stopwatch.reset();

    final seeds = <_ClusterSeedBucket>[];
    final sortedCoarseBuckets = coarseBuckets.toList()
      ..sort((a, b) => a.pages.first.compareTo(b.pages.first));

    for (final coarseBucket in sortedCoarseBuckets) {
      final splitBuckets = await _splitBySmartGrouping(
        coarseBucket,
        analyzedPages,
        settings.smartGroupingLevel,
      );
      seeds.addAll(splitBuckets);
    }

    // Render sequentially (pdfrx serialises rendering anyway), but merge each
    // preview in a background isolate so the next group can render meanwhile.
    final previewFutures = <Future<PreviewMergeResult>>[];
    var previewPageCount = 0;
    for (final bucket in seeds) {
      final previewPages = _choosePreviewPages(bucket.pages);
      previewPageCount += previewPages.length;
      final rendered = await PreviewMergeService.renderPages(
        document: document,
        pageNumbers: previewPages,
        pageWidth: bucket.pageWidth,
        pageHeight: bucket.pageHeight,
      );
      previewFutures.add(
        PreviewMergeService.merge(rendered, edgeFilter: settings.edgeFilter),
      );
    }
    _logTiming(
      'preview render (${seeds.length} clusters, $previewPageCount pages)',
      stopwatch,
    );
    final previews = await Future.wait(previewFutures);
    _logTiming('preview merge wait', stopwatch);

    final clusters = <PageCluster>[];
    for (var i = 0; i < seeds.length; i++) {
      final bucket = seeds[i];
      final preview = previews[i];
      final autoCrop = _clampCropToPage(preview.autoCrop);

      clusters.add(
        PageCluster(
          id: '${bucket.id}-$i',
          parity: bucket.parity,
          layoutLabel: bucket.layoutLabel,
          groupingReason: bucket.groupingReason,
          pageWidth: bucket.pageWidth,
          pageHeight: bucket.pageHeight,
          pages: List.unmodifiable(bucket.pages),
          previewImageBytes: preview.pngBytes,
          previewSize: preview.size,
          previewBgraBytes: preview.bgraBytes,
          previewPixelWidth: preview.width,
          previewPixelHeight: preview.height,
          cropRects: [autoCrop],
          aspectRatioLocks: const [null],
          containsOutlierPage: bucket.containsOutlierPage,
        ),
      );
    }

    return clusters;
  }

  Future<Map<int, PageAnalysis>> _analyzePages(
    PdfDocument document, {
    required ClusterSettings settings,
    required String? filePath,
    required String? password,
  }) async {
    final stopwatch = Stopwatch()..start();
    final pages = document.pages
        .where((page) => !settings.excludedPages.contains(page.pageNumber))
        .toList(growable: false);

    if (filePath != null) {
      final parallel = await ParallelPageAnalysis.analyze(
        filePath: filePath,
        password: password,
        pageNumbers: [for (final page in pages) page.pageNumber],
        edgeFilter: settings.edgeFilter,
      );
      // Only trust a complete result; otherwise redo serially.
      if (parallel != null && parallel.length == pages.length) {
        _logTiming(
          'page analysis (${pages.length} pages, parallel x${ParallelPageAnalysis.workerCount})',
          stopwatch,
        );
        return parallel;
      }
    }

    final serial = await PageAnalysisService.analyzePages(
      pages,
      edgeFilter: settings.edgeFilter,
    );
    _logTiming('page analysis (${pages.length} pages, serial)', stopwatch);
    return serial;
  }

  Future<PdfProject> rebuildProject(
    PdfProject project, {
    required ClusterSettings settings,
  }) async {
    final clusters = await buildClusters(
      project.document,
      settings: settings,
      filePath: project.filePath,
      password: project.password,
    );
    return PdfProject(
      filePath: project.filePath,
      fileName: project.fileName,
      document: project.document,
      clusters: clusters,
      pageCount: project.pageCount,
      settings: settings,
      password: project.password,
    );
  }

  /// Precise per-page mode: one group per page, each with an auto crop
  /// detected on its own high-resolution render. Previews are left empty and
  /// loaded on demand ([loadPreview]) to keep memory bounded.
  Future<List<PageCluster>> _buildPerPageClusters(
    PdfDocument document, {
    required ClusterSettings settings,
    required String? filePath,
    required String? password,
  }) async {
    final stopwatch = Stopwatch()..start();
    final pages = document.pages
        .where((page) => !settings.excludedPages.contains(page.pageNumber))
        .toList(growable: false);
    final crops = await detectPerPageCrops(
      document,
      pageNumbers: [for (final page in pages) page.pageNumber],
      edgeFilter: settings.edgeFilter,
      filePath: filePath,
      password: password,
    );
    _logTiming('per-page crops (${pages.length} pages)', stopwatch);

    return [
      for (final page in pages)
        _lazyPerPageCluster(
          page,
          crops[page.pageNumber] ?? CropRect.full,
        ),
    ];
  }

  PageCluster _lazyPerPageCluster(PdfPage page, CropRect crop) {
    final previewHeight =
        math.max(1, (_previewWidth * page.height / page.width).round());
    final pageNumber = page.pageNumber;
    return PageCluster(
      id: 'page-$pageNumber',
      parity: PageParity.ofPage(pageNumber),
      layoutLabel: _l10n.perPageLayout,
      groupingReason: _l10n.perPageGroupingReason(
        page.width.round(),
        page.height.round(),
      ),
      pageWidth: page.width,
      pageHeight: page.height,
      pages: List.unmodifiable([pageNumber]),
      previewImageBytes: Uint8List(0),
      previewSize: Size(_previewWidth.toDouble(), previewHeight.toDouble()),
      previewBgraBytes: Uint8List(0),
      previewPixelWidth: _previewWidth,
      previewPixelHeight: previewHeight,
      cropRects: [_clampCropToPage(crop)],
      aspectRatioLocks: const [null],
    );
  }

  /// Auto crop of each page from its own render at [perPageCropLongSide],
  /// on all cores where supported, otherwise serially through pdfrx.
  Future<Map<int, CropRect>> detectPerPageCrops(
    PdfDocument document, {
    required List<int> pageNumbers,
    required EdgeFilterSettings edgeFilter,
    String? filePath,
    String? password,
  }) async {
    if (filePath != null) {
      final parallel = await ParallelPageAnalysis.detectCrops(
        filePath: filePath,
        password: password,
        pageNumbers: pageNumbers,
        edgeFilter: edgeFilter,
        targetLongSide: perPageCropLongSide,
      );
      if (parallel != null && parallel.length == pageNumbers.length) {
        return parallel;
      }
    }
    return AutoCropService.detectPages(
      [for (final pageNumber in pageNumbers) document.pages[pageNumber - 1]],
      targetLongSide: perPageCropLongSide,
      edgeFilter: edgeFilter,
    );
  }

  /// Whether [cluster] is a per-page group whose preview pixels are not kept
  /// (they are loaded on demand), so crops must be detected from the page.
  static bool isLazyPerPageCluster(PageCluster cluster) =>
      cluster.pages.length == 1 && cluster.previewBgraBytes.isEmpty;

  /// Renders the display preview of a lazily loaded per-page group. Only the
  /// PNG is kept; the raw pixels are dropped to bound memory.
  Future<PageCluster> loadPreview(PdfDocument document, PageCluster cluster) async {
    final preview = await PreviewMergeService.buildClusterPreview(
      document: document,
      pageNumbers: cluster.pages,
      pageWidth: cluster.pageWidth,
      pageHeight: cluster.pageHeight,
      targetWidth: _previewWidth,
    );
    return cluster.copyWith(
      previewImageBytes: preview.pngBytes,
      previewSize: preview.size,
      previewPixelWidth: preview.width,
      previewPixelHeight: preview.height,
    );
  }

  Future<PageCluster> rebuildAutoCropForCluster(
    PdfDocument document,
    PageCluster cluster,
    EdgeFilterSettings edgeFilter,
  ) async {
    if (isLazyPerPageCluster(cluster)) {
      final crops = await detectPerPageCrops(
        document,
        pageNumbers: cluster.pages,
        edgeFilter: edgeFilter,
      );
      return cluster.copyWith(
        cropRects: [_clampCropToPage(crops[cluster.pages.first] ?? CropRect.full)],
        aspectRatioLocks: const [null],
      );
    }
    final pixels = cluster.previewBgraBytes;
    final width = cluster.previewPixelWidth;
    final height = cluster.previewPixelHeight;
    final autoCrop = await Isolate.run(
      () => AutoCropService.detectFromBgraPixels(
        pixels: pixels,
        width: width,
        height: height,
        edgeFilter: edgeFilter,
      ),
    );
    return cluster.copyWith(
      cropRects: [_clampCropToPage(autoCrop)],
      aspectRatioLocks: const [null],
    );
  }

  Future<PageCluster> createManualClusterFromPages(
    PdfDocument document, {
    required List<int> pages,
    required PageParity parity,
    List<CropRect>? cropRects,
    List<CropAspectRatioLock?>? aspectRatioLocks,
  }) async {
    final sortedPages = [...pages]..sort();
    final firstPage = document.pages[sortedPages.first - 1];
    final previewPages = _choosePreviewPages(sortedPages);
    final preview = await PreviewMergeService.buildClusterPreview(
      document: document,
      pageNumbers: previewPages,
      pageWidth: firstPage.width,
      pageHeight: firstPage.height,
    );

    final suggestedCrop = _clampCropToPage(preview.autoCrop);

    return PageCluster(
      id: 'manual-${sortedPages.join("-")}-${DateTime.now().microsecondsSinceEpoch}',
      parity: parity,
      layoutLabel: _manualLayoutLabel(
        pages: sortedPages,
        parity: parity,
      ),
      groupingReason: _buildManualGroupingReason(
        parity: parity,
        pageWidth: firstPage.width,
        pageHeight: firstPage.height,
        pageCount: sortedPages.length,
      ),
      pageWidth: firstPage.width,
      pageHeight: firstPage.height,
      pages: List.unmodifiable(sortedPages),
      previewImageBytes: preview.pngBytes,
      previewSize: preview.size,
      previewBgraBytes: preview.bgraBytes,
      previewPixelWidth: preview.width,
      previewPixelHeight: preview.height,
      cropRects: cropRects != null ? List.of(cropRects) : [suggestedCrop],
      aspectRatioLocks: aspectRatioLocks != null
          ? List<CropAspectRatioLock?>.of(aspectRatioLocks)
          : List<CropAspectRatioLock?>.filled(
              cropRects != null ? cropRects.length : 1,
              null,
            ),
      containsOutlierPage: false,
    );
  }

  Future<List<_ClusterSeedBucket>> _splitBySmartGrouping(
    _ClusterSeedBucket bucket,
    Map<int, PageAnalysis> analyzedPages,
    SmartGroupingLevel level,
  ) async {
    if (level == SmartGroupingLevel.basic || bucket.pages.length <= 1) {
      return [
        bucket.copyWith(
          layoutLabel: analyzedPages[bucket.pages.first]?.layoutLabel ?? _l10n.mixedLayout,
          groupingReason: _buildGroupingReason(
            parity: bucket.parity,
            layoutLabel: analyzedPages[bucket.pages.first]?.layoutLabel ?? _l10n.mixedLayout,
            pageWidth: bucket.pageWidth,
            pageHeight: bucket.pageHeight,
            pageCount: bucket.pages.length,
            smartGroupingApplied: false,
            containsOutlierPage: false,
          ),
          containsOutlierPage: false,
        ),
      ];
    }

    final strict = level == SmartGroupingLevel.strict;
    final threshold = strict ? 0.13 : 0.2;

    final sortedPages = [...bucket.pages]..sort();
    // Pages without an analysis can't be compared; each stays on its own.
    final analyzed = [
      for (final page in sortedPages)
        if (analyzedPages[page] != null) page,
    ];
    final unanalyzed = [
      for (final page in sortedPages)
        if (analyzedPages[page] == null) page,
    ];
    final clusters = await PageClustering.cluster(
      [for (final page in analyzed) analyzedPages[page]!.fingerprint],
      threshold,
    );
    final pageGroups = <List<int>>[
      for (final cluster in clusters) [for (final i in cluster) analyzed[i]],
      for (final page in unanalyzed) [page],
    ];

    final resolvedBuckets = pageGroups.map((group) {
      final pages = [...group]..sort();
      return _ClusterSeedBucket(
        id: '${bucket.id}-${pages.first}',
        parity: bucket.parity,
        layoutLabel: _resolveLayoutLabelForBucket(pages, analyzedPages),
        groupingReason: _buildGroupingReason(
          parity: bucket.parity,
          layoutLabel: _resolveLayoutLabelForBucket(pages, analyzedPages),
          pageWidth: bucket.pageWidth,
          pageHeight: bucket.pageHeight,
          pageCount: pages.length,
          smartGroupingApplied: true,
          containsOutlierPage: false,
        ),
        pageWidth: bucket.pageWidth,
        pageHeight: bucket.pageHeight,
        pages: pages,
      );
    }).toList()
      ..sort((a, b) => a.pages.first.compareTo(b.pages.first));

    return _splitOutlierPages(
      resolvedBuckets,
      analyzedPages,
      // A page is an outlier when it is farther from its group's mean than
      // both a floor and a multiple of the group's median spread. Strict mode
      // splits outliers more readily so it doesn't end up coarser than
      // balanced mode. Below a floor of ~0.11, ordinary page-to-page variation
      // starts being flagged, hence 0.12 for strict.
      minDistance: strict ? 0.12 : 0.14,
      medianFactor: strict ? 2.2 : 2.4,
    );
  }

  static void _logTiming(String phase, Stopwatch stopwatch) {
    if (kReleaseMode) {
      return;
    }
    debugPrint('[perf] $phase: ${stopwatch.elapsedMilliseconds} ms');
    stopwatch.reset();
  }

  CropRect _clampCropToPage(CropRect crop) {
    return CropRect(
      left: crop.left.clamp(0.0, 1.0).toDouble(),
      top: crop.top.clamp(0.0, 1.0).toDouble(),
      right: crop.right.clamp(0.0, 1.0).toDouble(),
      bottom: crop.bottom.clamp(0.0, 1.0).toDouble(),
    ).normalized();
  }

  double _median(List<double> values) {
    if (values.isEmpty) {
      return 0;
    }
    final sorted = [...values]..sort();
    final middle = sorted.length ~/ 2;
    if (sorted.length.isOdd) {
      return sorted[middle];
    }
    return (sorted[middle - 1] + sorted[middle]) / 2;
  }

  List<int> _choosePreviewPages(List<int> pages) {
    if (pages.length <= _maxPreviewPages) {
      return pages;
    }
    final result = <int>[];
    final step = pages.length / _maxPreviewPages;
    for (var i = 0; i < _maxPreviewPages; i++) {
      result.add(pages[(i * step).floor()]);
    }
    return result;
  }

  List<_ClusterSeedBucket> _splitOutlierPages(
    List<_ClusterSeedBucket> buckets,
    Map<int, PageAnalysis> analyzedPages, {
    required double minDistance,
    required double medianFactor,
  }) {
    final result = <_ClusterSeedBucket>[];
    for (final bucket in buckets) {
      if (bucket.pages.length <= 2) {
        result.add(bucket);
        continue;
      }

      final analyses = bucket.pages
          .map((page) => analyzedPages[page])
          .whereType<PageAnalysis>()
          .toList(growable: false);
      if (analyses.length <= 2) {
        result.add(bucket);
        continue;
      }

      // Compare against the group's mean fingerprint rather than its first
      // page, which may itself be the odd one out (a cover, a chapter opener).
      final reference = PageFingerprint.average(
        [for (final analysis in analyses) analysis.fingerprint],
      );
      final distances = analyses
          .map((analysis) => analysis.fingerprint.distanceTo(reference))
          .toList(growable: false);
      final medianDistance = _median(distances);
      final outlierPages = <int>[];
      final normalPages = <int>[];

      for (var i = 0; i < analyses.length; i++) {
        if (distances[i] > math.max(minDistance, medianDistance * medianFactor)) {
          outlierPages.add(analyses[i].pageNumber);
        } else {
          normalPages.add(analyses[i].pageNumber);
        }
      }

      if (outlierPages.isEmpty || normalPages.isEmpty) {
        result.add(bucket);
        continue;
      }

      result.add(
        bucket.copyWith(
          pages: normalPages,
          containsOutlierPage: false,
          layoutLabel: _resolveLayoutLabelForBucket(normalPages, analyzedPages),
          groupingReason: _buildGroupingReason(
            parity: bucket.parity,
            layoutLabel: _resolveLayoutLabelForBucket(normalPages, analyzedPages),
            pageWidth: bucket.pageWidth,
            pageHeight: bucket.pageHeight,
            pageCount: normalPages.length,
            smartGroupingApplied: true,
            containsOutlierPage: false,
          ),
        ),
      );
      for (final pageNumber in outlierPages) {
        result.add(
          bucket.copyWith(
            id: '${bucket.id}-outlier-$pageNumber',
            pages: [pageNumber],
            layoutLabel:
                '${analyzedPages[pageNumber]?.layoutLabel ?? _l10n.anomalyPage} · ${_l10n.outlierSuffix}',
            groupingReason: _buildGroupingReason(
              parity: bucket.parity,
              layoutLabel:
                  '${analyzedPages[pageNumber]?.layoutLabel ?? _l10n.anomalyPage} · ${_l10n.outlierSuffix}',
              pageWidth: bucket.pageWidth,
              pageHeight: bucket.pageHeight,
              pageCount: 1,
              smartGroupingApplied: true,
              containsOutlierPage: true,
            ),
            containsOutlierPage: true,
          ),
        );
      }
    }
    result.sort((a, b) => a.pages.first.compareTo(b.pages.first));
    return result;
  }

  String _resolveLayoutLabelForBucket(
    List<int> pages,
    Map<int, PageAnalysis> analyzedPages,
  ) {
    final counts = <String, int>{};
    for (final page in pages) {
      final label = analyzedPages[page]?.layoutLabel ?? _l10n.mixedLayout;
      counts.update(label, (value) => value + 1, ifAbsent: () => 1);
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.isEmpty ? _l10n.mixedLayout : sorted.first.key;
  }

  String _manualLayoutLabel({
    required List<int> pages,
    required PageParity parity,
  }) {
    if (pages.length == 1) {
      return _l10n.manualSinglePage;
    }
    return parity == PageParity.mixed ? _l10n.manualMixedGroup : _l10n.manualGroup;
  }

  static String _buildGroupingReason({
    required PageParity parity,
    required String layoutLabel,
    required double pageWidth,
    required double pageHeight,
    required int pageCount,
    required bool smartGroupingApplied,
    required bool containsOutlierPage,
  }) {
    final roundedWidth = pageWidth.round();
    final roundedHeight = pageHeight.round();
    return L10n.current.groupingReason(
      parityLabel: parity.label,
      layoutLabel: layoutLabel,
      roundedWidth: roundedWidth,
      roundedHeight: roundedHeight,
      pageCount: pageCount,
      smartGroupingApplied: smartGroupingApplied,
      containsOutlierPage: containsOutlierPage,
    );
  }

  String _buildManualGroupingReason({
    required PageParity parity,
    required double pageWidth,
    required double pageHeight,
    required int pageCount,
  }) {
    final roundedWidth = pageWidth.round();
    final roundedHeight = pageHeight.round();
    return L10n.current.manualGroupingReason(
      parityLabel: parity.label,
      roundedWidth: roundedWidth,
      roundedHeight: roundedHeight,
      pageCount: pageCount,
    );
  }
}

class _ClusterSeedBucket {
  _ClusterSeedBucket({
    required this.id,
    required this.parity,
    required this.layoutLabel,
    required this.groupingReason,
    required this.pageWidth,
    required this.pageHeight,
    List<int>? pages,
    this.containsOutlierPage = false,
  }) : pages = pages ?? <int>[];

  final String id;
  final PageParity parity;
  final String layoutLabel;
  final String groupingReason;
  final double pageWidth;
  final double pageHeight;
  final List<int> pages;
  final bool containsOutlierPage;

  _ClusterSeedBucket copyWith({
    String? id,
    PageParity? parity,
    String? layoutLabel,
    String? groupingReason,
    double? pageWidth,
    double? pageHeight,
    List<int>? pages,
    bool? containsOutlierPage,
  }) {
    return _ClusterSeedBucket(
      id: id ?? this.id,
      parity: parity ?? this.parity,
      layoutLabel: layoutLabel ?? this.layoutLabel,
      groupingReason: groupingReason ?? this.groupingReason,
      pageWidth: pageWidth ?? this.pageWidth,
      pageHeight: pageHeight ?? this.pageHeight,
      pages: pages ?? this.pages,
      containsOutlierPage: containsOutlierPage ?? this.containsOutlierPage,
    );
  }
}
