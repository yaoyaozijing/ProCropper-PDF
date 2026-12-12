#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <optional>

#include "single_instance.h"

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project,
                             bool headless)
    : project_(project), headless_(headless) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());

  single_instance_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "procropper_pdf/single_instance",
          &flutter::StandardMethodCodec::GetInstance());
  single_instance_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() != "getPendingFiles") {
          result->NotImplemented();
          return;
        }
        flutter::EncodableList files;
        for (const auto& argument : pending_arguments_) {
          files.emplace_back(argument);
        }
        pending_arguments_.clear();
        dart_ready_ = true;
        result->Success(flutter::EncodableValue(files));
      });
  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), "procropper_pdf/window",
          &flutter::StandardMethodCodec::GetInstance());
  window_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() != "getWindowHandle") {
          result->NotImplemented();
          return;
        }
        result->Success(flutter::EncodableValue(
            static_cast<int64_t>(reinterpret_cast<intptr_t>(GetHandle()))));
      });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());
  if (headless_) {
    // Command-line mode: Dart does the work and exits; never show a window.
    return true;
  }
  single_instance::RegisterWindow(GetHandle());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (!headless_) {
    single_instance::UnregisterWindow(GetHandle());
  }
  single_instance_channel_ = nullptr;
  window_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == WM_COPYDATA) {
    std::vector<std::string> arguments;
    if (single_instance::DecodeCopyData(
            reinterpret_cast<const COPYDATASTRUCT*>(lparam), &arguments)) {
      HandleForwardedArguments(std::move(arguments));
      return TRUE;
    }
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}

void FlutterWindow::HandleForwardedArguments(
    std::vector<std::string> arguments) {
  if (arguments.empty()) {
    return;
  }
  if (!dart_ready_ || !single_instance_channel_) {
    pending_arguments_.insert(pending_arguments_.end(), arguments.begin(),
                              arguments.end());
    return;
  }
  flutter::EncodableList files;
  for (const auto& argument : arguments) {
    files.emplace_back(argument);
  }
  single_instance_channel_->InvokeMethod(
      "openFiles", std::make_unique<flutter::EncodableValue>(files));
}
