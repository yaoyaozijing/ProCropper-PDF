import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Receives command line arguments forwarded by later launches of the app.
///
/// On Windows and Linux the native runner keeps the app to a single instance:
/// launching it again (e.g. opening a PDF from the file manager) forwards the
/// arguments to the running instance instead of starting a new one. macOS
/// (LaunchServices) and the mobile platforms are single-instance natively;
/// Android delivers new files through [AndroidIncomingPdfService].
class SingleInstanceService {
  static const MethodChannel _channel =
      MethodChannel('procropper_pdf/single_instance');

  static bool get _isSupported =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux);

  Future<void> bind({
    required Future<void> Function(List<String> arguments) onArguments,
  }) async {
    if (!_isSupported) {
      return;
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method != 'openFiles') {
        return;
      }
      final arguments = _toStrings(call.arguments);
      if (arguments.isNotEmpty) {
        await onArguments(arguments);
      }
    });

    // Arguments forwarded while the Dart side was still starting up.
    final pending = _toStrings(
      await _channel.invokeMethod<List<Object?>>('getPendingFiles'),
    );
    if (pending.isNotEmpty) {
      await onArguments(pending);
    }
  }

  Future<void> unbind() async {
    if (!_isSupported) {
      return;
    }
    _channel.setMethodCallHandler(null);
  }

  static List<String> _toStrings(Object? value) {
    if (value is! List) {
      return const [];
    }
    return value.whereType<String>().where((s) => s.isNotEmpty).toList();
  }
}
