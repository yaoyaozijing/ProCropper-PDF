#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <flutter/encodable_value.h>

#include <memory>
#include <string>
#include <vector>

#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  // A |headless| window (command-line mode) is never shown and takes no part
  // in single-instance forwarding.
  explicit FlutterWindow(const flutter::DartProject& project,
                         bool headless = false);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // The project to run.
  flutter::DartProject project_;

  bool headless_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // Receives arguments forwarded by later launches (single instance).
  void HandleForwardedArguments(std::vector<std::string> arguments);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      single_instance_channel_;
  // Reports this window's handle so Dart can bind window_manager to it.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;
  // Arguments received before Dart asked for them via getPendingFiles.
  std::vector<std::string> pending_arguments_;
  bool dart_ready_ = false;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
