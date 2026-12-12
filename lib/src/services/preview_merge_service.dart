import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

import '../models/cluster_settings.dart';
import '../models/crop_rect.dart';
import 'auto_crop_service.dart';

class PreviewMergeResult {
  const PreviewMergeResult({
    required this.pngBytes,
    required this.size,
    required this.bgraBytes,
    required this.width,
    required this.height,
    required this.autoCrop,
  });

  final Uint8List pngBytes;
  final Size size;
  final Uint8List bgraBytes;
  final int width;
  final int height;

  /// Auto crop detected on the merged preview with the requested edge filter.
  final CropRect autoCrop;
}

/// Pages rendered for a cluster preview, ready to be merged off the UI isolate.
class RenderedPreviewPages {
  const RenderedPreviewPages({
    required this.width,
    required this.height,
    required this.pages,
  });

  final int width;
  final int height;
  final List<TransferableTypedData> pages;
}

class PreviewMergeService {
  static const double _identicalPixelsThreshold = 0.8;

  static Future<PreviewMergeResult> buildClusterPreview({
    required PdfDocument document,
    required List<int> pageNumbers,
    required double pageWidth,
    required double pageHeight,
    EdgeFilterSettings edgeFilter = const EdgeFilterSettings(),
    int targetWidth = 900,
  }) async {
    final rendered = await renderPages(
      document: document,
      pageNumbers: pageNumbers,
      pageWidth: pageWidth,
      pageHeight: pageHeight,
      targetWidth: targetWidth,
    );
    return merge(rendered, edgeFilter: edgeFilter);
  }

  /// Renders the pages via pdfrx. Only copies the pixel buffers on the calling
  /// isolate; all per-pixel work happens in [merge].
  static Future<RenderedPreviewPages> renderPages({
    required PdfDocument document,
    required List<int> pageNumbers,
    required double pageWidth,
    required double pageHeight,
    int targetWidth = 900,
  }) async {
    final renderHeight = math.max(1, (targetWidth * pageHeight / pageWidth).round());
    final expectedLength = targetWidth * renderHeight * 4;
    final pages = <TransferableTypedData>[];

    for (final pageNumber in pageNumbers) {
      final page = document.pages[pageNumber - 1];
      final image = await page.render(
        fullWidth: targetWidth.toDouble(),
        fullHeight: renderHeight.toDouble(),
      );
      if (image == null) {
        continue;
      }
      try {
        final pixels = image.pixels;
        if (pixels.lengthInBytes < expectedLength) {
          continue;
        }
        pages.add(TransferableTypedData.fromList([pixels]));
      } finally {
        image.dispose();
      }
    }

    return RenderedPreviewPages(
      width: targetWidth,
      height: renderHeight,
      pages: pages,
    );
  }

  /// Merges the rendered pages into the overlay preview, encodes it to PNG and
  /// detects the auto crop, all in a background isolate.
  static Future<PreviewMergeResult> merge(
    RenderedPreviewPages rendered, {
    EdgeFilterSettings edgeFilter = const EdgeFilterSettings(),
  }) async {
    final raw = await Isolate.run(() => _mergeSync(rendered, edgeFilter));
    return PreviewMergeResult(
      pngBytes: raw.pngBytes,
      size: Size(raw.width.toDouble(), raw.height.toDouble()),
      bgraBytes: raw.bgraBytes,
      width: raw.width,
      height: raw.height,
      autoCrop: raw.autoCrop,
    );
  }

  static _RawMergeResult _mergeSync(
    RenderedPreviewPages rendered,
    EdgeFilterSettings edgeFilter,
  ) {
    final width = rendered.width;
    final height = rendered.height;
    final pixelCount = width * height;
    final sum = Uint32List(pixelCount);
    final sumSquares = Uint32List(pixelCount);
    final minimum = Uint8List(pixelCount)..fillRange(0, pixelCount, 255);
    var renderedCount = 0;

    for (final transferable in rendered.pages) {
      final pixels = transferable.materialize().asUint8List();
      for (var i = 0, o = 0; i < pixelCount; i++, o += 4) {
        final b = pixels[o];
        final g = pixels[o + 1];
        final r = pixels[o + 2];
        final grayscale = ((r * 299) + (g * 587) + (b * 114)) ~/ 1000;
        sum[i] += grayscale;
        sumSquares[i] += grayscale * grayscale;
        if (grayscale < minimum[i]) {
          minimum[i] = grayscale;
        }
      }
      renderedCount++;
    }

    final Uint8List gray;
    if (renderedCount == 0) {
      // Matches the previous behaviour: an all-black (zeroed) placeholder.
      gray = Uint8List(pixelCount);
    } else {
      gray = _buildOverlay(
        sum: sum,
        sumSquares: sumSquares,
        fallbackOverlay: minimum,
        pixelCount: pixelCount,
        renderedCount: renderedCount,
      );
    }

    final bgra = Uint8List(pixelCount * 4);
    for (var i = 0, o = 0; i < pixelCount; i++, o += 4) {
      final value = gray[i];
      bgra[o] = value;
      bgra[o + 1] = value;
      bgra[o + 2] = value;
      bgra[o + 3] = renderedCount == 0 ? 0 : 255;
    }

    final image = img.Image.fromBytes(
      width: width,
      height: height,
      bytes: gray.buffer,
      numChannels: 1,
    );
    final pngBytes = img.encodePng(image, level: 1, filter: img.PngFilter.sub);

    final autoCrop = AutoCropService.detectFromBgraPixels(
      pixels: bgra,
      width: width,
      height: height,
      edgeFilter: edgeFilter,
    );

    return _RawMergeResult(
      pngBytes: pngBytes,
      bgraBytes: bgra,
      width: width,
      height: height,
      autoCrop: autoCrop,
    );
  }

  static Uint8List _buildOverlay({
    required Uint32List sum,
    required Uint32List sumSquares,
    required Uint8List fallbackOverlay,
    required int pixelCount,
    required int renderedCount,
  }) {
    if (renderedCount <= 1) {
      return fallbackOverlay;
    }

    final overlay = Uint8List(pixelCount);
    var identicalPixels = 0;
    var whitePixels = 0;

    for (var i = 0; i < pixelCount; i++) {
      final s = sum[i];
      final mean = s / renderedCount;
      final varianceNumerator = sumSquares[i] - ((s * s) / renderedCount);
      final variance = math.max(0.0, varianceNumerator / (renderedCount - 1));
      final clamped = (255 - math.sqrt(variance).round()).clamp(0, 255);
      overlay[i] = clamped;

      if (mean < 255) {
        if (clamped == 255) {
          identicalPixels++;
        }
      } else {
        whitePixels++;
      }
    }

    if (identicalPixels > (pixelCount * _identicalPixelsThreshold) - whitePixels) {
      return fallbackOverlay;
    }

    return overlay;
  }
}

class _RawMergeResult {
  const _RawMergeResult({
    required this.pngBytes,
    required this.bgraBytes,
    required this.width,
    required this.height,
    required this.autoCrop,
  });

  final Uint8List pngBytes;
  final Uint8List bgraBytes;
  final int width;
  final int height;
  final CropRect autoCrop;
}
