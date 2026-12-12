import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

import '../l10n/app_localizations.dart';
import '../models/cluster_settings.dart';
import '../models/crop_aspect_ratio_lock.dart';
import '../models/crop_rect.dart';
import '../models/crop_clipboard.dart';
import '../models/page_cluster.dart';
import '../models/page_parity.dart';
import '../models/pdf_project.dart';
import '../services/pdf_export_service.dart';
import '../services/pdf_project_service.dart';

enum ApplyTarget {
  currentCluster,
  allClusters,
  evenClusters,
  oddClusters,
}

class PdfEditorController extends ChangeNotifier {
  PdfEditorController({
    PdfProjectService? projectService,
    PdfExportService? exportService,
  }) : _projectService = projectService ?? PdfProjectService(),
       _exportService = exportService ?? PdfExportService();

  final PdfProjectService _projectService;
  final PdfExportService _exportService;

  PdfProject? _project;
  int _selectedClusterIndex = 0;
  int _selectedRectIndex = 0;
  bool _isBusy = false;
  bool _isExporting = false;
  String? _status;
  String? _exportStatus;
  double? _exportProgress;
  String? _lastExportPath;
  String? _lastExportError;
  CropClipboard? _clipboard;

  /// Per-page previews loaded on demand: ids being loaded, and loaded ids in
  /// least-recently-used order (oldest first) for eviction.
  final Set<String> _loadingPreviewIds = {};
  final List<String> _lazyPreviewLru = [];
  static const int _maxLazyPreviews = 48;

  AppLocalizations get _l10n => L10n.current;

  PdfProject? get project => _project;
  bool get isBusy => _isBusy;
  bool get isExporting => _isExporting;
  String? get status => _status;
  String? get exportStatus => _exportStatus;
  double? get exportProgress => _exportProgress;
  String? get lastExportPath => _lastExportPath;
  String? get lastExportError => _lastExportError;
  bool get hasClipboard => _clipboard != null;
  ClusterSettings get settings => _project?.settings ?? const ClusterSettings();
  List<PageCluster> get clusters => _project?.clusters ?? const [];
  int get selectedClusterIndex => _selectedClusterIndex;
  int get selectedRectIndex => _selectedRectIndex;
  PageCluster? get selectedCluster =>
      clusters.isEmpty ? null : clusters[_selectedClusterIndex.clamp(0, clusters.length - 1)];

  Future<void> openFile(
    String filePath, {
    ClusterSettings initialSettings = const ClusterSettings(),
    PdfPasswordProvider? passwordProvider,
  }) async {
    final status =
        initialSettings.perPage ? _l10n.perPageDetecting : _l10n.loadingPdf;
    await _runBusy(status, () async {
      final previousProject = _project;
      _resetTransientState();
      _resetLazyPreviews();
      _project = null;
      notifyListeners();
      await previousProject?.dispose();
      _project = await _projectService.open(
        filePath,
        settings: initialSettings,
        passwordProvider: passwordProvider,
      );
      _selectedClusterIndex = 0;
      _selectedRectIndex = 0;
    });
  }

  void selectCluster(int index) {
    _selectedClusterIndex = index;
    _selectedRectIndex = 0;
    notifyListeners();
  }

  void selectRect(int index) {
    _selectedRectIndex = index;
    notifyListeners();
  }

  void updateSelectedRect(CropRect rect) {
    final cluster = selectedCluster;
    if (cluster == null || cluster.cropRects.isEmpty) {
      return;
    }
    final updatedRects = [...cluster.cropRects];
    updatedRects[_selectedRectIndex] = rect.normalized();
    _replaceCluster(cluster.copyWith(cropRects: updatedRects));
  }

  void updateSelectedRectAspectRatioLock(CropAspectRatioLock? aspectRatioLock) {
    final cluster = selectedCluster;
    if (cluster == null || cluster.cropRects.isEmpty) {
      return;
    }
    final updatedLocks = [...cluster.aspectRatioLocks];
    updatedLocks[_selectedRectIndex] = aspectRatioLock;
    _replaceCluster(cluster.copyWith(aspectRatioLocks: updatedLocks));
  }

  void addRect() {
    final cluster = selectedCluster;
    if (cluster == null) {
      return;
    }
    final updatedRects = [...cluster.cropRects, CropRect.full];
    final updatedLocks = [...cluster.aspectRatioLocks, null];
    _replaceCluster(
      cluster.copyWith(cropRects: updatedRects, aspectRatioLocks: updatedLocks),
    );
    _selectedRectIndex = updatedRects.length - 1;
    notifyListeners();
  }

  void createRect(CropRect rect) {
    final cluster = selectedCluster;
    if (cluster == null) {
      return;
    }
    final updatedRects = [...cluster.cropRects, rect.normalized()];
    final updatedLocks = [...cluster.aspectRatioLocks, null];
    _replaceCluster(
      cluster.copyWith(cropRects: updatedRects, aspectRatioLocks: updatedLocks),
    );
    _selectedRectIndex = updatedRects.length - 1;
    notifyListeners();
  }

  void removeSelectedRect() {
    final cluster = selectedCluster;
    if (cluster == null || cluster.cropRects.length <= 1) {
      return;
    }
    final updatedRects = [...cluster.cropRects]..removeAt(_selectedRectIndex);
    final updatedLocks = [...cluster.aspectRatioLocks]..removeAt(_selectedRectIndex);
    _replaceCluster(
      cluster.copyWith(cropRects: updatedRects, aspectRatioLocks: updatedLocks),
    );
    _selectedRectIndex = _selectedRectIndex.clamp(0, updatedRects.length - 1);
    notifyListeners();
  }

  void splitSelectedRectVertically() {
    final cluster = selectedCluster;
    if (cluster == null || cluster.cropRects.isEmpty) {
      return;
    }
    final rect = cluster.cropRects[_selectedRectIndex];
    final middle = (rect.left + rect.right) / 2;
    final split = [
      rect.copyWith(right: middle),
      rect.copyWith(left: middle),
    ].where((item) => item.isValid).toList();
    final updatedRects = [...cluster.cropRects]
      ..removeAt(_selectedRectIndex)
      ..insertAll(_selectedRectIndex, split);
    final updatedLocks = [...cluster.aspectRatioLocks]
      ..removeAt(_selectedRectIndex)
      ..insertAll(
        _selectedRectIndex,
        List<CropAspectRatioLock?>.filled(split.length, null),
      );
    _replaceCluster(
      cluster.copyWith(cropRects: updatedRects, aspectRatioLocks: updatedLocks),
    );
    notifyListeners();
  }

  void splitSelectedRectHorizontally() {
    final cluster = selectedCluster;
    if (cluster == null || cluster.cropRects.isEmpty) {
      return;
    }
    final rect = cluster.cropRects[_selectedRectIndex];
    final middle = (rect.top + rect.bottom) / 2;
    final split = [
      rect.copyWith(bottom: middle),
      rect.copyWith(top: middle),
    ].where((item) => item.isValid).toList();
    final updatedRects = [...cluster.cropRects]
      ..removeAt(_selectedRectIndex)
      ..insertAll(_selectedRectIndex, split);
    final updatedLocks = [...cluster.aspectRatioLocks]
      ..removeAt(_selectedRectIndex)
      ..insertAll(
        _selectedRectIndex,
        List<CropAspectRatioLock?>.filled(split.length, null),
      );
    _replaceCluster(
      cluster.copyWith(cropRects: updatedRects, aspectRatioLocks: updatedLocks),
    );
    notifyListeners();
  }

  void expandSelectedRectToFullPage() {
    final cluster = selectedCluster;
    if (cluster == null || cluster.cropRects.isEmpty) {
      return;
    }
    final updatedRects = [...cluster.cropRects];
    updatedRects[_selectedRectIndex] = CropRect.full;
    _replaceCluster(cluster.copyWith(cropRects: updatedRects));
  }

  void copyCurrentRects() {
    final cluster = selectedCluster;
    if (cluster == null) {
      return;
    }
    _clipboard = CropClipboard(
      cropRects: cluster.cropRects.map((rect) => rect.normalized()).toList(),
      aspectRatioLocks: List<CropAspectRatioLock?>.of(cluster.aspectRatioLocks),
      sourceClusterId: cluster.id,
    );
    notifyListeners();
  }

  void pasteRectsToSelectedCluster() {
    final cluster = selectedCluster;
    if (cluster == null || _clipboard == null) {
      return;
    }
    _replaceCluster(
      cluster.copyWith(
        cropRects: _clipboard!.cropRects.map((rect) => rect.normalized()).toList(),
        aspectRatioLocks: List<CropAspectRatioLock?>.of(_clipboard!.aspectRatioLocks),
      ),
    );
  }

  Future<void> recalculateAutoCropForSelectedCluster() async {
    final cluster = selectedCluster;
    final project = _project;
    if (cluster == null || project == null) {
      return;
    }
    await _runBusy(_l10n.recalculatingCurrentAutoCrop, () async {
      final rebuilt = await _projectService.rebuildAutoCropForCluster(
        project.document,
        cluster,
        project.settings.edgeFilter,
      );
      _replaceCluster(rebuilt);
      _selectedRectIndex = 0;
    });
  }

  Future<void> recalculateAutoCropForAllClusters() async {
    if (_project == null) {
      return;
    }
    await _runBusy(_l10n.recalculatingAllAutoCrop, () async {
      // Per-page groups are detected in one parallel batch, not one by one.
      final lazyPages = [
        for (final cluster in clusters)
          if (PdfProjectService.isLazyPerPageCluster(cluster)) cluster.pages.first,
      ];
      final perPageCrops = lazyPages.isEmpty
          ? const <int, CropRect>{}
          : await _projectService.detectPerPageCrops(
              _project!.document,
              pageNumbers: lazyPages,
              edgeFilter: _project!.settings.edgeFilter,
              filePath: _project!.filePath,
              password: _project!.password,
            );
      final rebuiltClusters = <PageCluster>[];
      for (final cluster in clusters) {
        final perPageCrop = PdfProjectService.isLazyPerPageCluster(cluster)
            ? perPageCrops[cluster.pages.first]
            : null;
        if (perPageCrop != null) {
          rebuiltClusters.add(
            cluster.copyWith(
              cropRects: [perPageCrop.normalized()],
              aspectRatioLocks: const [null],
            ),
          );
          continue;
        }
        rebuiltClusters.add(
          await _projectService.rebuildAutoCropForCluster(
            _project!.document,
            cluster,
            _project!.settings.edgeFilter,
          ),
        );
      }
      _project = PdfProject(
        filePath: _project!.filePath,
        fileName: _project!.fileName,
        document: _project!.document,
        clusters: rebuiltClusters,
        pageCount: _project!.pageCount,
        settings: _project!.settings,
        password: _project!.password,
      );
      _selectedRectIndex = 0;
    });
  }

  void applyCurrentRectsTo(ApplyTarget target) {
    final source = selectedCluster;
    if (source == null) {
      return;
    }

    final sourceRects = source.cropRects.map((rect) => rect.normalized()).toList();
    final sourceLocks = List<CropAspectRatioLock?>.of(source.aspectRatioLocks);
    final currentClusters = [...clusters];

    for (var i = 0; i < currentClusters.length; i++) {
      final cluster = currentClusters[i];
      final shouldApply = switch (target) {
        ApplyTarget.currentCluster => cluster.id == source.id,
        ApplyTarget.allClusters => true,
        ApplyTarget.evenClusters => cluster.parity == PageParity.even,
        ApplyTarget.oddClusters => cluster.parity == PageParity.odd,
      };
      if (shouldApply) {
        currentClusters[i] = cluster.copyWith(
          cropRects: sourceRects,
          aspectRatioLocks: sourceLocks,
        );
      }
    }

      _project = PdfProject(
        filePath: _project!.filePath,
        fileName: _project!.fileName,
        document: _project!.document,
        clusters: currentClusters,
        pageCount: _project!.pageCount,
        settings: _project!.settings,
        password: _project!.password,
      );
    notifyListeners();
  }

  Future<void> regroup({
    required bool separateOddEven,
    required Set<int> excludedPages,
    required SmartGroupingLevel smartGroupingLevel,
    required EdgeFilterSettings edgeFilter,
    bool? perPage,
  }) async {
    if (_project == null) {
      return;
    }

    final nextPerPage = perPage ?? _project!.settings.perPage;
    await _runBusy(nextPerPage ? _l10n.perPageDetecting : _l10n.regrouping, () async {
      final nextSettings = ClusterSettings(
        separateOddEven: separateOddEven,
        excludedPages: {...excludedPages},
        smartGroupingLevel: smartGroupingLevel,
        edgeFilter: edgeFilter,
        perPage: nextPerPage,
      );
      _resetLazyPreviews();
      _project = await _projectService.rebuildProject(
        _project!,
        settings: nextSettings,
      );
      _selectedClusterIndex = 0;
      _selectedRectIndex = 0;
    });
  }

  Future<void> mergeClusters(List<int> selectedIndices) async {
    if (_project == null || selectedIndices.length < 2) {
      return;
    }

    final sourceClusters = selectedIndices.map((index) => clusters[index]).toList();
    final firstCluster = sourceClusters.first;
    final hasMixedPageSizes = sourceClusters.any((cluster) {
      return cluster.pageWidth != firstCluster.pageWidth ||
          cluster.pageHeight != firstCluster.pageHeight;
    });
    if (hasMixedPageSizes) {
      throw FormatException(_l10n.cannotMergeDifferentSizes);
    }

    await _runBusy(_l10n.mergingGroups, () async {
      final sortedIndices = [...selectedIndices]..sort();
      final sourceClusters = sortedIndices.map((index) => clusters[index]).toList();
      final mergedPages = sourceClusters.expand((cluster) => cluster.pages).toList()..sort();
      final newCluster = await _projectService.createManualClusterFromPages(
        _project!.document,
        pages: mergedPages,
        parity: PageParity.combine(
          sourceClusters.map((cluster) => cluster.parity),
        ),
        cropRects: sourceClusters.first.cropRects.map((rect) => rect.normalized()).toList(),
        aspectRatioLocks: List<CropAspectRatioLock?>.of(sourceClusters.first.aspectRatioLocks),
      );

      final updatedClusters = <PageCluster>[];
      for (var i = 0; i < clusters.length; i++) {
        if (!sortedIndices.contains(i)) {
          updatedClusters.add(clusters[i]);
        }
      }
      updatedClusters.add(newCluster);
      updatedClusters.sort((a, b) => a.pages.first.compareTo(b.pages.first));

      _project = PdfProject(
        filePath: _project!.filePath,
        fileName: _project!.fileName,
        document: _project!.document,
        clusters: updatedClusters,
        pageCount: _project!.pageCount,
        settings: _project!.settings,
        password: _project!.password,
      );
      _selectedClusterIndex = updatedClusters.indexOf(newCluster);
      _selectedRectIndex = 0;
    });
  }

  Future<void> createClusterFromPages(Set<int> pageNumbers) async {
    if (_project == null || pageNumbers.isEmpty) {
      return;
    }

    await _runBusy(_l10n.creatingGroup, () async {
      final selectedPages = pageNumbers.toList()..sort();
      final newCluster = await _projectService.createManualClusterFromPages(
        _project!.document,
        pages: selectedPages,
        parity: PageParity.ofPages(selectedPages),
      );

      final updatedClusters = <PageCluster>[];
      for (final cluster in clusters) {
        final remainingPages = cluster.pages.where((page) => !pageNumbers.contains(page)).toList()..sort();
        if (remainingPages.isEmpty) {
          continue;
        }
        if (remainingPages.length == cluster.pages.length) {
          updatedClusters.add(cluster);
          continue;
        }
        updatedClusters.add(
          await _projectService.createManualClusterFromPages(
            _project!.document,
            pages: remainingPages,
            parity: PageParity.ofPages(remainingPages),
            cropRects: cluster.cropRects.map((rect) => rect.normalized()).toList(),
            aspectRatioLocks: List<CropAspectRatioLock?>.of(cluster.aspectRatioLocks),
          ),
        );
      }

      updatedClusters.add(newCluster);
      updatedClusters.sort((a, b) => a.pages.first.compareTo(b.pages.first));

      _project = PdfProject(
        filePath: _project!.filePath,
        fileName: _project!.fileName,
        document: _project!.document,
        clusters: updatedClusters,
        pageCount: _project!.pageCount,
        settings: _project!.settings,
        password: _project!.password,
      );
      _selectedClusterIndex = updatedClusters.indexOf(newCluster);
      _selectedRectIndex = 0;
    });
  }

  Future<String?> export({String? destinationPath, String? destinationUri}) async {
    if (_project == null || _isExporting) {
      return null;
    }

    final currentProject = _project!;
    final pageCropMap = <int, List<CropRect>>{};
    for (final cluster in clusters) {
      final snapshotRects = cluster.cropRects.map((rect) => rect.normalized()).toList(growable: false);
      for (final pageNumber in cluster.pages) {
        pageCropMap[pageNumber] = snapshotRects;
      }
    }

    String? outputPath;
    _isExporting = true;
    _exportProgress = 0;
    _exportStatus = _l10n.preparingExport;
    _lastExportPath = null;
    _lastExportError = null;
    notifyListeners();
    try {
      outputPath = await _exportService.export(
        project: currentProject,
        pageCropMap: pageCropMap,
        destinationPath: destinationPath,
        destinationUri: destinationUri,
        password: currentProject.password,
        onProgress: (progress, message) {
          _exportProgress = progress;
          _exportStatus = message;
          notifyListeners();
        },
      );
      _exportProgress = 1;
      _exportStatus = _l10n.exportCompleted;
      _lastExportPath = outputPath;
      _lastExportError = null;
      return outputPath;
    } catch (error) {
      _exportProgress = null;
      _exportStatus = _l10n.exportFailed;
      _lastExportPath = null;
      _lastExportError = error.toString();
      rethrow;
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }

  void dismissExportFeedback() {
    _exportProgress = null;
    _exportStatus = null;
    _lastExportPath = null;
    _lastExportError = null;
    notifyListeners();
  }

  Future<void> disposeProject() async {
    final current = _project;
    _resetTransientState();
    _project = null;
    notifyListeners();
    await current?.dispose();
  }

  void _resetTransientState() {
    _selectedClusterIndex = 0;
    _selectedRectIndex = 0;
    _clipboard = null;
    _lastExportPath = null;
    _lastExportError = null;
    _exportProgress = null;
    _exportStatus = null;
  }

  /// Loads the on-demand preview of the group at [index] (precise per-page
  /// mode). Keeps at most [_maxLazyPreviews] loaded, evicting the least
  /// recently used ones other than the selected group.
  Future<void> ensurePreviewLoaded(int index) async {
    final project = _project;
    if (project == null || index < 0 || index >= project.clusters.length) {
      return;
    }
    final cluster = project.clusters[index];
    if (cluster.previewImageBytes.isNotEmpty) {
      _touchLazyPreview(cluster.id);
      return;
    }
    if (!_loadingPreviewIds.add(cluster.id)) {
      return;
    }
    try {
      final loaded = await _projectService.loadPreview(project.document, cluster);
      // The project may have been regrouped or closed meanwhile.
      if (_project == null || !identical(_project!.document, project.document)) {
        return;
      }
      final currentIndex = clusters.indexWhere((c) => c.id == cluster.id);
      if (currentIndex < 0) {
        return;
      }
      // Keep the current crops: the user may have edited them meanwhile.
      final updated = [...clusters];
      updated[currentIndex] = updated[currentIndex].copyWith(
        previewImageBytes: loaded.previewImageBytes,
        previewSize: loaded.previewSize,
        previewPixelWidth: loaded.previewPixelWidth,
        previewPixelHeight: loaded.previewPixelHeight,
      );
      _touchLazyPreview(cluster.id);
      _evictLazyPreviews(updated);
      _setClusters(updated);
    } catch (_) {
      // A failed preview leaves the placeholder; the crop is unaffected.
    } finally {
      _loadingPreviewIds.remove(cluster.id);
    }
  }

  void _touchLazyPreview(String id) {
    _lazyPreviewLru
      ..remove(id)
      ..add(id);
  }

  void _evictLazyPreviews(List<PageCluster> updated) {
    final selectedId = selectedCluster?.id;
    var index = 0;
    while (_lazyPreviewLru.length > _maxLazyPreviews &&
        index < _lazyPreviewLru.length) {
      final id = _lazyPreviewLru[index];
      final clusterIndex = updated.indexWhere((c) => c.id == id);
      if (id == selectedId) {
        index++;
        continue;
      }
      _lazyPreviewLru.removeAt(index);
      if (clusterIndex >= 0 &&
          PdfProjectService.isLazyPerPageCluster(updated[clusterIndex])) {
        updated[clusterIndex] =
            updated[clusterIndex].copyWith(previewImageBytes: Uint8List(0));
      }
    }
  }

  void _resetLazyPreviews() {
    _lazyPreviewLru.clear();
    _loadingPreviewIds.clear();
  }

  void _setClusters(List<PageCluster> updatedClusters) {
    _project = PdfProject(
      filePath: _project!.filePath,
      fileName: _project!.fileName,
      document: _project!.document,
      clusters: updatedClusters,
      pageCount: _project!.pageCount,
      settings: _project!.settings,
      password: _project!.password,
    );
    notifyListeners();
  }

  void _replaceCluster(PageCluster updatedCluster) {
    if (_project == null) {
      return;
    }
    final updatedClusters = [...clusters];
    updatedClusters[_selectedClusterIndex] = updatedCluster;
    _project = PdfProject(
      filePath: _project!.filePath,
      fileName: _project!.fileName,
      document: _project!.document,
      clusters: updatedClusters,
      pageCount: _project!.pageCount,
      settings: _project!.settings,
      password: _project!.password,
    );
    notifyListeners();
  }

  Future<void> _runBusy(String status, Future<void> Function() action) async {
    _isBusy = true;
    _status = status;
    notifyListeners();
    try {
      await action();
      _status = null;
    } catch (error) {
      _status = error.toString();
      rethrow;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(disposeProject());
    super.dispose();
  }

  Future<String?> createAndroidDocumentUri({
    required String fileName,
    String mimeType = 'application/pdf',
  }) {
    return _exportService.createDocumentUri(
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  Future<String?> createTemporaryExportPath() {
    final currentProject = _project;
    if (currentProject == null) {
      return Future.value(null);
    }
    return _exportService.createTemporaryExportPath(currentProject.filePath);
  }

  Future<void> deleteTemporaryExport(String path) {
    return _exportService.deleteTemporaryExport(path);
  }
}
