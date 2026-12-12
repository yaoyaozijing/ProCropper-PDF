import 'dart:ffi';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

/// The app's own native window (Windows and macOS), resolved once at
/// startup so the title bar widgets always act on it.
abstract final class MainWindow {
  static const MethodChannel _channel = MethodChannel('procropper_pdf/window');

  static Window? _window;

  /// Null until [resolve] has run, and on platforms without a custom title
  /// bar.
  static Window? get current => _window;

  /// Finds the main window. On Windows it is still hidden at startup (the
  /// runner shows it after the first frame), so it is bound through the
  /// handle the runner reports rather than guessed as the "current" window.
  static Future<Window?> resolve() async {
    try {
      if (Platform.isWindows) {
        final handle = await _channel.invokeMethod<int>('getWindowHandle');
        if (handle != null && handle != 0) {
          _window = Window.createWithNativeWindow(
            Pointer<Void>.fromAddress(handle),
          );
        }
      }
      _window ??= WindowManager.instance.getCurrent();
    } catch (error) {
      debugPrint('[window] cannot resolve the main window: $error');
    }
    return _window;
  }
}
