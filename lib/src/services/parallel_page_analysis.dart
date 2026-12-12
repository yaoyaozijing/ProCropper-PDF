import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/cluster_settings.dart';
import '../models/crop_rect.dart';
import 'auto_crop_service.dart';
import 'page_analysis_service.dart';

/// Runs the per-page grouping analysis on several CPU cores.
///
/// PDFium keeps process-global state and is not thread-safe, and pdfrx funnels
/// every call through a single worker isolate. To analyse pages in parallel,
/// each worker isolate here loads its *own copy* of the PDFium shared library
/// (a copied file loads as a separate module with separate globals) and opens
/// the document independently.
///
/// Supported where PDFium ships as a standalone shared library: Windows,
/// Linux and Android. On iOS/macOS pdfrx links PDFium statically into the app,
/// so there is nothing to copy and [analyze] returns null; the caller then
/// falls back to the serial pdfrx path. Any failure also returns null.
class ParallelPageAnalysis {
  /// Below this many pages, worker start-up costs more than it saves.
  static const int minPagesForParallel = 32;
  static const int maxWorkers = 8;

  static Future<void> _lock = Future<void>.value();

  static bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isAndroid);

  static int get workerCount =>
      math.min(maxWorkers, Platform.numberOfProcessors - 1);

  /// Grouping analyses keyed by page number, or null when parallel analysis
  /// is unavailable or failed.
  static Future<Map<int, PageAnalysis>?> analyze({
    required String filePath,
    required String? password,
    required List<int> pageNumbers,
    required EdgeFilterSettings edgeFilter,
    int targetLongSide = 240,
  }) async {
    final result = await _runTask(
      task: _WorkerTask.analysis,
      filePath: filePath,
      password: password,
      pageNumbers: pageNumbers,
      edgeFilter: edgeFilter,
      targetLongSide: targetLongSide,
    );
    return result?.cast<int, PageAnalysis>();
  }

  /// Per-page auto crops (each page detected on its own render) keyed by page
  /// number, or null when parallel detection is unavailable or failed.
  static Future<Map<int, CropRect>?> detectCrops({
    required String filePath,
    required String? password,
    required List<int> pageNumbers,
    required EdgeFilterSettings edgeFilter,
    required int targetLongSide,
  }) async {
    final result = await _runTask(
      task: _WorkerTask.autoCrop,
      filePath: filePath,
      password: password,
      pageNumbers: pageNumbers,
      edgeFilter: edgeFilter,
      targetLongSide: targetLongSide,
    );
    return result?.cast<int, CropRect>();
  }

  static Future<Map<int, Object>?> _runTask({
    required _WorkerTask task,
    required String filePath,
    required String? password,
    required List<int> pageNumbers,
    required EdgeFilterSettings edgeFilter,
    required int targetLongSide,
  }) async {
    if (!isSupportedPlatform ||
        pageNumbers.length < minPagesForParallel ||
        workerCount < 2) {
      return null;
    }

    // Serialise runs: library copies must never be used by two workers at once.
    final previous = _lock;
    final done = Completer<void>();
    _lock = done.future;
    await previous;
    try {
      final libraries = await _prepareLibraries(workerCount);
      if (libraries == null) {
        return null;
      }
      return await _run(
        task: task,
        libraries: libraries,
        filePath: filePath,
        password: password,
        pageNumbers: pageNumbers,
        edgeFilter: edgeFilter,
        targetLongSide: targetLongSide,
      );
    } catch (error) {
      debugPrint('[parallel-analysis] falling back to serial: $error');
      return null;
    } finally {
      done.complete();
    }
  }

  static Future<Map<int, Object>?> _run({
    required _WorkerTask task,
    required List<String> libraries,
    required String filePath,
    required String? password,
    required List<int> pageNumbers,
    required EdgeFilterSettings edgeFilter,
    required int targetLongSide,
  }) async {
    final workers = libraries.length;
    final futures = <Future<Object?>>[];
    for (var i = 0; i < workers; i++) {
      // Interleave pages so heavy runs of pages spread across workers.
      final assigned = [
        for (var j = i; j < pageNumbers.length; j += workers) pageNumbers[j],
      ];
      futures.add(
        _spawnWorker(
          _WorkerJob(
            task: task,
            libraryPath: libraries[i],
            filePath: filePath,
            password: password,
            pageNumbers: assigned,
            edgeFilter: edgeFilter,
            targetLongSide: targetLongSide,
          ),
        ),
      );
    }

    final result = <int, Object>{};
    for (final reply in await Future.wait(futures)) {
      if (reply is! Map<int, Object>) {
        debugPrint('[parallel-analysis] worker failed: $reply');
        return null;
      }
      result.addAll(reply);
    }
    return result;
  }

  static Future<Object?> _spawnWorker(_WorkerJob job) async {
    final port = ReceivePort();
    try {
      await Isolate.spawn(
        _workerMain,
        (port.sendPort, job),
        onError: port.sendPort,
        onExit: port.sendPort,
        debugName: 'ProCropperPdfiumWorker',
      );
      // First message is the result, an error list from onError, or null from
      // onExit if the isolate died without replying.
      return await port.first;
    } finally {
      port.close();
    }
  }

  /// Copies the PDFium library once per worker and verifies that every copy
  /// really is a separate module.
  static Future<List<String>?> _prepareLibraries(int count) async {
    final source = _findLoadedPdfiumLibrary();
    if (source == null) {
      debugPrint('[parallel-analysis] PDFium library file not found');
      return null;
    }
    final sourceFile = File(source);
    final stat = await sourceFile.stat();
    final extension = p.extension(source);
    final cacheRoot = await getTemporaryDirectory();
    // Keyed by size + mtime so an app update never reuses stale copies.
    final directory = Directory(
      p.join(
        cacheRoot.path,
        'procropper_pdfium_workers',
        '${stat.size}_${stat.modified.millisecondsSinceEpoch}',
      ),
    );
    await directory.create(recursive: true);

    final copies = <String>[];
    for (var i = 0; i < count; i++) {
      final copy = File(p.join(directory.path, 'pdfium_worker_$i$extension'));
      if (!await copy.exists() || await copy.length() != stat.size) {
        final temp = File('${copy.path}.tmp');
        await sourceFile.copy(temp.path);
        await temp.rename(copy.path);
      }
      copies.add(copy.path);
    }

    // Safety check: if the platform loader deduplicated any copy (e.g. by
    // soname), two workers would share one PDFium instance and crash. Compare
    // the address of an exported function across all modules.
    final addresses = <int>{
      DynamicLibrary.open(source).lookup<Void>('FPDF_LoadPage').address,
    };
    for (final copy in copies) {
      final address = DynamicLibrary.open(copy).lookup<Void>('FPDF_LoadPage').address;
      if (!addresses.add(address)) {
        debugPrint('[parallel-analysis] library copies are not isolated');
        return null;
      }
    }
    return copies;
  }

  static String? _findLoadedPdfiumLibrary() {
    if (Platform.isWindows) {
      final path = p.join(p.dirname(Platform.resolvedExecutable), 'pdfium.dll');
      return File(path).existsSync() ? path : null;
    }
    // Linux / Android: pdfrx has already loaded PDFium by the time the
    // document is open, so read its real path from the process memory map.
    try {
      for (final line in File('/proc/self/maps').readAsLinesSync()) {
        final index = line.indexOf('/');
        if (index < 0) {
          continue;
        }
        final path = line.substring(index).trim();
        if (p.basename(path) == 'libpdfium.so' && File(path).existsSync()) {
          return path;
        }
      }
    } catch (_) {
      // Fall through.
    }
    return null;
  }
}

enum _WorkerTask { analysis, autoCrop }

class _WorkerJob {
  const _WorkerJob({
    required this.task,
    required this.libraryPath,
    required this.filePath,
    required this.password,
    required this.pageNumbers,
    required this.edgeFilter,
    required this.targetLongSide,
  });

  final _WorkerTask task;
  final String libraryPath;
  final String filePath;
  final String? password;
  final List<int> pageNumbers;
  final EdgeFilterSettings edgeFilter;
  final int targetLongSide;
}

typedef _VoidN = Void Function();
typedef _VoidD = void Function();
typedef _LoadDocN = Pointer<Void> Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _LoadPageN = Pointer<Void> Function(Pointer<Void>, Int32);
typedef _LoadPageD = Pointer<Void> Function(Pointer<Void>, int);
typedef _PtrN = Void Function(Pointer<Void>);
typedef _PtrD = void Function(Pointer<Void>);
typedef _FloatN = Float Function(Pointer<Void>);
typedef _FloatD = double Function(Pointer<Void>);
typedef _IntPtrN = Int32 Function(Pointer<Void>);
typedef _IntPtrD = int Function(Pointer<Void>);
typedef _BufferN = Pointer<Uint8> Function(Pointer<Void>);
typedef _BmpCreateN = Pointer<Void> Function(Int32, Int32, Int32);
typedef _BmpCreateD = Pointer<Void> Function(int, int, int);
typedef _FillN = Int32 Function(Pointer<Void>, Int32, Int32, Int32, Int32, Uint32);
typedef _FillD = int Function(Pointer<Void>, int, int, int, int, int);
typedef _RenderN = Void Function(
  Pointer<Void>, Pointer<Void>, Int32, Int32, Int32, Int32, Int32, Int32);
typedef _RenderD = void Function(
  Pointer<Void>, Pointer<Void>, int, int, int, int, int, int);

const int _fpdfAnnot = 0x01;

void _workerMain((SendPort, _WorkerJob) message) {
  final (reply, job) = message;
  final lib = DynamicLibrary.open(job.libraryPath);
  final init = lib.lookupFunction<_VoidN, _VoidD>('FPDF_InitLibrary');
  final destroy = lib.lookupFunction<_VoidN, _VoidD>('FPDF_DestroyLibrary');
  final loadDocument = lib.lookupFunction<_LoadDocN, _LoadDocN>('FPDF_LoadDocument');
  final closeDocument = lib.lookupFunction<_PtrN, _PtrD>('FPDF_CloseDocument');
  final loadPage = lib.lookupFunction<_LoadPageN, _LoadPageD>('FPDF_LoadPage');
  final closePage = lib.lookupFunction<_PtrN, _PtrD>('FPDF_ClosePage');
  final pageWidth = lib.lookupFunction<_FloatN, _FloatD>('FPDF_GetPageWidthF');
  final pageHeight = lib.lookupFunction<_FloatN, _FloatD>('FPDF_GetPageHeightF');
  final createBitmap = lib.lookupFunction<_BmpCreateN, _BmpCreateD>('FPDFBitmap_Create');
  final fillRect = lib.lookupFunction<_FillN, _FillD>('FPDFBitmap_FillRect');
  final bitmapBuffer = lib.lookupFunction<_BufferN, _BufferN>('FPDFBitmap_GetBuffer');
  final bitmapStride = lib.lookupFunction<_IntPtrN, _IntPtrD>('FPDFBitmap_GetStride');
  final destroyBitmap = lib.lookupFunction<_PtrN, _PtrD>('FPDFBitmap_Destroy');
  final renderPage = lib.lookupFunction<_RenderN, _RenderD>('FPDF_RenderPageBitmap');

  init();
  final path = job.filePath.toNativeUtf8();
  final password = job.password == null ? nullptr : job.password!.toNativeUtf8();
  final document = loadDocument(path, password);
  try {
    if (document == nullptr) {
      reply.send('FPDF_LoadDocument failed');
      return;
    }
    final results = <int, Object>{};
    for (final pageNumber in job.pageNumbers) {
      final page = loadPage(document, pageNumber - 1);
      if (page == nullptr) {
        reply.send('FPDF_LoadPage($pageNumber) failed');
        return;
      }
      try {
        final width = pageWidth(page);
        final height = pageHeight(page);
        // Same sizing as PageAnalysisService.analyzePage / AutoCropService.
        final scale = job.targetLongSide / math.max(width, height);
        final w = math.max(1, (width * scale).round());
        final h = math.max(1, (height * scale).round());
        final bitmap = createBitmap(w, h, 0);
        if (bitmap == nullptr) {
          reply.send('FPDFBitmap_Create failed');
          return;
        }
        try {
          fillRect(bitmap, 0, 0, w, h, 0xFFFFFFFF);
          renderPage(bitmap, page, 0, 0, w, h, 0, _fpdfAnnot);
          final stride = bitmapStride(bitmap);
          final source = bitmapBuffer(bitmap).asTypedList(stride * h);
          final pixels = Uint8List(w * h * 4);
          final rowBytes = w * 4;
          for (var y = 0; y < h; y++) {
            pixels.setRange(y * rowBytes, (y + 1) * rowBytes, source, y * stride);
          }
          results[pageNumber] = switch (job.task) {
            _WorkerTask.analysis => PageAnalysisService.analyzePixels(
                pageNumber: pageNumber,
                pageWidth: width,
                pageHeight: height,
                pixels: pixels,
                width: w,
                height: h,
                edgeFilter: job.edgeFilter,
              ),
            _WorkerTask.autoCrop => AutoCropService.detectFromBgraPixels(
                pixels: pixels,
                width: w,
                height: h,
                edgeFilter: job.edgeFilter,
              ),
          };
        } finally {
          destroyBitmap(bitmap);
        }
      } finally {
        closePage(page);
      }
    }
    reply.send(results);
  } finally {
    if (document != nullptr) {
      closeDocument(document);
    }
    malloc.free(path);
    if (password != nullptr) {
      malloc.free(password);
    }
    destroy();
  }
}
