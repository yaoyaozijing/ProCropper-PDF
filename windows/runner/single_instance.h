#ifndef RUNNER_SINGLE_INSTANCE_H_
#define RUNNER_SINGLE_INSTANCE_H_

#include <windows.h>

#include <string>
#include <vector>

// Keeps ProCropper PDF to a single running instance per app data location.
//
// The first instance owns a named mutex and tags its top-level window with a
// window property. A later launch finds that window, forwards its command
// line arguments (e.g. a PDF opened from Explorer) via WM_COPYDATA, brings it
// to the foreground and exits.
namespace single_instance {

// dwData marker for WM_COPYDATA messages carrying forwarded arguments.
constexpr ULONG_PTR kCopyDataId = 0x50435046;  // 'PCPF'

// Tries to become the primary instance. Returns false when another instance
// is already running; |arguments| have then been forwarded to it and the
// caller should exit.
bool AcquireOrForward(const std::vector<std::string>& arguments);

// Marks |window| as the primary instance's window so later launches find it.
void RegisterWindow(HWND window);
void UnregisterWindow(HWND window);

// Decodes the UTF-8, NUL-separated arguments of a forwarded WM_COPYDATA.
// Returns false when the message is not one of ours.
bool DecodeCopyData(const COPYDATASTRUCT* data,
                    std::vector<std::string>* arguments);

}  // namespace single_instance

#endif  // RUNNER_SINGLE_INSTANCE_H_
