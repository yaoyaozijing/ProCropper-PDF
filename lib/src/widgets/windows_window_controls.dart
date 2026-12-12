import 'dart:io';

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../services/main_window.dart';

/// Lets the user drag the (title-bar-less) window by [child] on Windows.
class WindowsDragToMoveArea extends StatelessWidget {
  const WindowsDragToMoveArea({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Platform.isWindows) {
      return child;
    }
    return DragToMoveArea(window: MainWindow.current, child: child);
  }
}

/// Minimize, maximize/restore and close buttons for the app bar on Windows,
/// drawn by window_manager's [WindowCaption] (Windows 11 style, with Snap
/// Layouts on the maximize button). Sits at the top right like the system's
/// own caption buttons, flush with the window's right edge. Elsewhere it is
/// just the app bar's trailing gap.
class WindowsWindowControls extends StatelessWidget {
  const WindowsWindowControls({super.key});

  static const double _buttonWidth = 46;

  @override
  Widget build(BuildContext context) {
    if (!Platform.isWindows) {
      return const SizedBox(width: 8);
    }
    return Align(
      alignment: Alignment.topRight,
      child: SizedBox(
        width: _buttonWidth * 3,
        height: kWindowCaptionHeight,
        child: WindowCaption(
          window: MainWindow.current,
          brightness: Theme.of(context).brightness,
          backgroundColor: Colors.transparent,
        ),
      ),
    );
  }
}
