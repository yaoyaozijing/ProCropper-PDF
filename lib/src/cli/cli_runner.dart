import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/cluster_settings.dart';
import '../state/pdf_editor_controller.dart';

/// Headless command-line mode: `procropper_pdf --cli <inputs...> [options]`.
///
/// Crops each input PDF with the same pipeline as the editor (grouping or
/// precise per-page detection, then auto crop) and writes the result without
/// showing a window. Supported on Windows and Linux.
class CliRunner {
  CliRunner._();

  static const String flag = '--cli';

  static const int exitOk = 0;
  static const int exitSomeFailed = 1;
  static const int exitUsage = 2;

  static bool get isSupportedPlatform => Platform.isWindows || Platform.isLinux;

  static bool isCliInvocation(List<String> args) =>
      isSupportedPlatform && args.contains(flag);

  static const String usage = '''
ProCropper PDF command-line mode

Usage:
  procropper_pdf_cli <input> [<input> ...] [options]      (Windows)
  procropper_pdf --cli <input> [<input> ...] [options]

<input> is a PDF file or a folder of PDFs.

Options:
  -o, --output <path>     Output file (one PDF input) or output folder.
                          Default: "<name>_cropped.pdf" next to each source.
      --per-page          Precise per-page mode: detect every page on its own.
      --level <level>     Grouping level: balanced (default) or strict.
      --no-odd-even       Do not separate odd and even pages.
      --exclude <pages>   Pages to leave uncropped, e.g. "1-3,10".
      --edge-filter <l,t,r,b>
                          Ignore this percentage of each page edge (left, top,
                          right, bottom) when detecting, e.g. "0,5,0,5".
  -r, --recursive         Also process PDFs in subfolders.
      --password <pwd>    Password for encrypted PDFs.
  -f, --overwrite         Replace existing output files (default: skip them).
  -h, --help              Show this help.

Exit codes: 0 success, 1 some files failed, 2 invalid arguments.''';

  /// Runs the command line and returns the process exit code.
  static Future<int> run(List<String> args) async {
    final _CliOptions options;
    try {
      options = _CliOptions.parse(args.where((arg) => arg != flag).toList());
    } on FormatException catch (error) {
      stderr.writeln('Error: ${error.message}');
      stderr.writeln('Run with --help for usage.');
      return exitUsage;
    }
    if (options.help) {
      stdout.writeln(usage);
      return exitOk;
    }

    final List<_Job> jobs;
    try {
      jobs = _planJobs(options);
    } on FormatException catch (error) {
      stderr.writeln('Error: ${error.message}');
      return exitUsage;
    }
    if (jobs.isEmpty) {
      stderr.writeln('Error: no PDF files found.');
      return exitUsage;
    }

    var succeeded = 0;
    var skipped = 0;
    var failed = 0;
    for (var index = 0; index < jobs.length; index++) {
      final job = jobs[index];
      final prefix = '[${index + 1}/${jobs.length}]';
      if (!options.overwrite && File(job.output).existsSync()) {
        stdout.writeln('$prefix skip ${job.input} (output exists: ${job.output})');
        skipped++;
        continue;
      }
      final stopwatch = Stopwatch()..start();
      final controller = PdfEditorController();
      try {
        await controller.openFile(
          job.input,
          initialSettings: options.settings,
          passwordProvider: _passwordProvider(options.password),
        );
        final groups = controller.clusters.length;
        await Directory(p.dirname(job.output)).create(recursive: true);
        final written = await controller.export(destinationPath: job.output);
        if (written == null) {
          throw StateError(controller.lastExportError ?? 'export failed');
        }
        stdout.writeln(
          '$prefix ok   ${job.input} -> $written '
          '(${options.settings.perPage ? 'per-page' : '$groups groups'}, '
          '${(stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s)',
        );
        succeeded++;
      } catch (error) {
        stderr.writeln('$prefix FAIL ${job.input}: $error');
        failed++;
      } finally {
        await controller.disposeProject();
        controller.dispose();
      }
    }

    stdout.writeln('Done: $succeeded cropped, $skipped skipped, $failed failed.');
    return failed == 0 ? exitOk : exitSomeFailed;
  }

  /// Tries no password first, then [password] once; then gives up.
  static Future<String?> Function() _passwordProvider(String? password) {
    var attempt = 0;
    return () async {
      attempt++;
      if (attempt == 1) {
        return '';
      }
      if (attempt == 2 && password != null) {
        return password;
      }
      return null;
    };
  }

  static List<_Job> _planJobs(_CliOptions options) {
    final sources = <(String file, String? baseDirectory)>[];
    for (final input in options.inputs) {
      final absolute = p.normalize(p.absolute(input));
      final type = FileSystemEntity.typeSync(absolute);
      if (type == FileSystemEntityType.directory) {
        final files = Directory(absolute)
            .listSync(recursive: options.recursive, followLinks: false)
            .whereType<File>()
            .map((file) => p.normalize(file.path))
            .where(_isPdf)
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        for (final file in files) {
          sources.add((file, absolute));
        }
      } else if (type == FileSystemEntityType.file) {
        if (!_isPdf(absolute)) {
          throw FormatException('not a PDF file: $input');
        }
        sources.add((absolute, null));
      } else {
        throw FormatException('input not found: $input');
      }
    }

    final output = options.output == null
        ? null
        : p.normalize(p.absolute(options.output!));
    // A single PDF input with an output ending in .pdf names the output file;
    // otherwise the output is a folder.
    final outputIsFile = output != null &&
        _isPdf(output) &&
        options.inputs.length == 1 &&
        sources.length == 1 &&
        sources.single.$2 == null;
    if (output != null && !outputIsFile && _isPdf(output)) {
      throw const FormatException(
        'with several inputs, --output must be a folder',
      );
    }

    final jobs = <_Job>[];
    for (final (file, baseDirectory) in sources) {
      // Never re-crop our own outputs when they sit inside an input folder.
      if (output != null &&
          !outputIsFile &&
          baseDirectory != null &&
          output != baseDirectory &&
          p.isWithin(output, file)) {
        continue;
      }
      final outputName = _croppedName(p.basename(file));
      final String target;
      if (outputIsFile) {
        target = output;
      } else if (output == null) {
        target = p.join(p.dirname(file), outputName);
      } else if (baseDirectory == null) {
        target = p.join(output, outputName);
      } else {
        // Keep the folder structure below the input folder.
        final relativeDirectory =
            p.dirname(p.relative(file, from: baseDirectory));
        target = p.join(output, relativeDirectory, outputName);
      }
      if (p.equals(target, file)) {
        throw FormatException('output would overwrite the source: $file');
      }
      jobs.add(_Job(file, p.normalize(target)));
    }
    return jobs;
  }

  static bool _isPdf(String path) => path.toLowerCase().endsWith('.pdf');

  static String _croppedName(String fileName) =>
      '${p.basenameWithoutExtension(fileName)}_cropped.pdf';
}

class _Job {
  const _Job(this.input, this.output);

  final String input;
  final String output;
}

class _CliOptions {
  _CliOptions({
    required this.inputs,
    required this.output,
    required this.settings,
    required this.recursive,
    required this.password,
    required this.overwrite,
    required this.help,
  });

  final List<String> inputs;
  final String? output;
  final ClusterSettings settings;
  final bool recursive;
  final String? password;
  final bool overwrite;
  final bool help;

  static _CliOptions parse(List<String> args) {
    final inputs = <String>[];
    String? output;
    String? password;
    var perPage = false;
    var separateOddEven = true;
    var level = SmartGroupingLevel.balanced;
    var excludedPages = <int>{};
    var edgeFilter = const EdgeFilterSettings();
    var recursive = false;
    var overwrite = false;
    var help = false;

    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      String value() {
        if (i + 1 >= args.length) {
          throw FormatException('missing value for $arg');
        }
        return args[++i];
      }

      switch (arg) {
        case '-h' || '--help':
          help = true;
        case '-o' || '--output':
          output = value();
        case '--per-page':
          perPage = true;
        case '--level':
          final name = value().toLowerCase();
          level = switch (name) {
            'balanced' => SmartGroupingLevel.balanced,
            'strict' => SmartGroupingLevel.strict,
            _ => throw FormatException(
                'unknown --level "$name" (use balanced or strict)',
              ),
          };
        case '--no-odd-even':
          separateOddEven = false;
        case '--odd-even':
          separateOddEven = true;
        case '--exclude':
          excludedPages = _parsePages(value());
        case '--edge-filter':
          edgeFilter = _parseEdgeFilter(value());
        case '-r' || '--recursive':
          recursive = true;
        case '--password':
          password = value();
        case '-f' || '--overwrite':
          overwrite = true;
        default:
          if (arg.startsWith('-') && arg.length > 1) {
            throw FormatException('unknown option $arg');
          }
          inputs.add(arg);
      }
    }

    if (!help && inputs.isEmpty) {
      throw const FormatException('no input given');
    }
    return _CliOptions(
      inputs: inputs,
      output: output,
      settings: ClusterSettings(
        separateOddEven: separateOddEven,
        excludedPages: excludedPages,
        smartGroupingLevel: level,
        edgeFilter: edgeFilter,
        perPage: perPage,
      ),
      recursive: recursive,
      password: password,
      overwrite: overwrite,
      help: help,
    );
  }

  static Set<int> _parsePages(String text) {
    final result = <int>{};
    for (final rawPart in text.split(',')) {
      final part = rawPart.trim();
      if (part.isEmpty) {
        continue;
      }
      final bounds = part.split('-').map((item) => int.tryParse(item.trim())).toList();
      if (bounds.any((bound) => bound == null || bound < 1) || bounds.length > 2) {
        throw FormatException('invalid page range "$part"');
      }
      final start = bounds.first!;
      final end = bounds.last!;
      for (var page = start < end ? start : end;
          page <= (start < end ? end : start);
          page++) {
        result.add(page);
      }
    }
    return result;
  }

  static EdgeFilterSettings _parseEdgeFilter(String text) {
    final values = text.split(',').map((item) => double.tryParse(item.trim())).toList();
    if (values.length != 4 || values.any((value) => value == null || value < 0)) {
      throw FormatException('invalid --edge-filter "$text" (expected l,t,r,b)');
    }
    double fraction(double? percent) => (percent! / 100).clamp(0.0, 0.45);
    return EdgeFilterSettings(
      left: fraction(values[0]),
      top: fraction(values[1]),
      right: fraction(values[2]),
      bottom: fraction(values[3]),
    );
  }
}
