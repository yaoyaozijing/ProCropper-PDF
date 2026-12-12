#include "single_instance.h"

#include <appmodel.h>

namespace single_instance {
namespace {

// Instances that share app data must not run side by side (Hive locks its
// settings files). Unpackaged builds (flutter run, a plain exe) all share
// %APPDATA%, so they share one key. An MSIX package gets its own redirected
// AppData, so its package family name keeps it separate from dev builds.
std::wstring InstanceKey() {
  UINT32 length = 0;
  if (::GetCurrentPackageFamilyName(&length, nullptr) ==
          ERROR_INSUFFICIENT_BUFFER &&
      length > 0) {
    std::wstring family(length, L'\0');
    if (::GetCurrentPackageFamilyName(&length, family.data()) ==
        ERROR_SUCCESS) {
      family.resize(wcslen(family.c_str()));
      return L"pkg." + family;
    }
  }
  return L"unpackaged";
}

const std::wstring& WindowPropertyName() {
  static const std::wstring name = L"ProCropperPDF.Instance." + InstanceKey();
  return name;
}

HWND FindPrimaryWindow() {
  HWND found = nullptr;
  ::EnumWindows(
      [](HWND window, LPARAM param) -> BOOL {
        if (::GetPropW(window, WindowPropertyName().c_str()) != nullptr) {
          *reinterpret_cast<HWND*>(param) = window;
          return FALSE;
        }
        return TRUE;
      },
      reinterpret_cast<LPARAM>(&found));
  return found;
}

}  // namespace

bool AcquireOrForward(const std::vector<std::string>& arguments) {
  const std::wstring mutex_name =
      L"Local\\ProCropperPDF.SingleInstance." + InstanceKey();
  // Intentionally never closed: the OS releases it when the process exits.
  ::CreateMutexW(nullptr, FALSE, mutex_name.c_str());
  if (::GetLastError() != ERROR_ALREADY_EXISTS) {
    return true;
  }

  // The primary instance may still be creating its window; wait briefly.
  HWND primary = nullptr;
  for (int attempt = 0; attempt < 50 && primary == nullptr; ++attempt) {
    primary = FindPrimaryWindow();
    if (primary == nullptr) {
      ::Sleep(100);
    }
  }
  if (primary == nullptr) {
    return false;
  }

  if (!arguments.empty()) {
    std::string payload;
    for (const auto& argument : arguments) {
      payload.append(argument);
      payload.push_back('\0');
    }
    COPYDATASTRUCT data = {};
    data.dwData = kCopyDataId;
    data.cbData = static_cast<DWORD>(payload.size());
    data.lpData = payload.data();
    ::SendMessageTimeoutW(primary, WM_COPYDATA, 0,
                          reinterpret_cast<LPARAM>(&data), SMTO_ABORTIFHUNG,
                          3000, nullptr);
  }

  if (::IsIconic(primary)) {
    ::ShowWindow(primary, SW_RESTORE);
  }
  ::SetForegroundWindow(primary);
  return false;
}

void RegisterWindow(HWND window) {
  ::SetPropW(window, WindowPropertyName().c_str(),
             reinterpret_cast<HANDLE>(static_cast<INT_PTR>(1)));
}

void UnregisterWindow(HWND window) {
  ::RemovePropW(window, WindowPropertyName().c_str());
}

bool DecodeCopyData(const COPYDATASTRUCT* data,
                    std::vector<std::string>* arguments) {
  if (data == nullptr || data->dwData != kCopyDataId) {
    return false;
  }
  const char* bytes = static_cast<const char*>(data->lpData);
  std::string current;
  for (DWORD i = 0; i < data->cbData; ++i) {
    if (bytes[i] == '\0') {
      if (!current.empty()) {
        arguments->push_back(current);
      }
      current.clear();
    } else {
      current.push_back(bytes[i]);
    }
  }
  if (!current.empty()) {
    arguments->push_back(current);
  }
  return true;
}

}  // namespace single_instance
