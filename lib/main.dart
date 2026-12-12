import 'dart:io';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'src/app.dart';
import 'src/cli/cli_runner.dart';
import 'src/services/main_window.dart';
import 'src/state/theme_controller.dart';

const Size _minimumWindowSize = Size(360, 560);

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (CliRunner.isCliInvocation(args)) {
    // Headless: the native runner keeps the window hidden in this mode.
    final code = await CliRunner.run(args);
    // Never hang on exit if a standard stream is unusable (no console).
    await Future.wait([stdout.flush(), stderr.flush()])
        .timeout(const Duration(seconds: 2), onTimeout: () => const [])
        .catchError((Object _) => const []);
    exit(code);
  }
  if (Platform.isWindows || Platform.isMacOS) {
    // Set up before the first frame: the runner shows the window after it.
    final window = await MainWindow.resolve();
    if (window != null) {
      window.titleBarStyle = TitleBarStyle.hidden;
      window.minimumSize = _minimumWindowSize.toNative();
    }
  }
  final initialPdfPath = _resolveInitialPdfPath(args);
  final themeController = await ThemeController.create();
  runApp(
    ProCropperPdfApp(
      themeController: themeController,
      initialPdfPath: initialPdfPath,
    ),
  );
}

String? _resolveInitialPdfPath(List<String> args) {
  for (final arg in args) {
    if (arg.toLowerCase().endsWith('.pdf')) {
      return arg;
    }
  }
  return null;
}
