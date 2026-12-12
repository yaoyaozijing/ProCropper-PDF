// procropper_pdf_cli.exe: console front end for the command-line mode.
//
// procropper_pdf.exe is a GUI-subsystem program, so shells do not wait for it
// and do not report its exit code. This small console program starts it with
// "--cli" plus the given arguments, hands over its own standard handles,
// waits for it and returns its exit code. Ctrl+C here also ends the child
// (job object), so a cancelled run leaves no hidden process behind.
#include <windows.h>

#include <string>

namespace {

// Quotes one argument following the CommandLineToArgvW rules.
std::wstring QuoteArgument(const std::wstring& argument) {
  if (!argument.empty() &&
      argument.find_first_of(L" \t\n\v\"") == std::wstring::npos) {
    return argument;
  }
  std::wstring quoted = L"\"";
  for (size_t i = 0;; ++i) {
    size_t backslashes = 0;
    while (i < argument.size() && argument[i] == L'\\') {
      ++i;
      ++backslashes;
    }
    if (i == argument.size()) {
      quoted.append(backslashes * 2, L'\\');
      break;
    }
    if (argument[i] == L'"') {
      quoted.append(backslashes * 2 + 1, L'\\');
    } else {
      quoted.append(backslashes, L'\\');
    }
    quoted.push_back(argument[i]);
  }
  quoted.push_back(L'"');
  return quoted;
}

std::wstring SiblingExecutable() {
  std::wstring path(MAX_PATH, L'\0');
  for (;;) {
    DWORD length = ::GetModuleFileNameW(nullptr, path.data(),
                                        static_cast<DWORD>(path.size()));
    if (length == 0) {
      return L"";
    }
    if (length < path.size()) {
      path.resize(length);
      break;
    }
    path.resize(path.size() * 2);
  }
  const size_t slash = path.find_last_of(L"\\/");
  return path.substr(0, slash + 1) + L"procropper_pdf.exe";
}

}  // namespace

int wmain(int argc, wchar_t** argv) {
  const std::wstring executable = SiblingExecutable();
  std::wstring command_line = QuoteArgument(executable) + L" --cli";
  for (int i = 1; i < argc; ++i) {
    command_line += L" " + QuoteArgument(argv[i]);
  }

  // Kill the child together with this process (e.g. on Ctrl+C).
  HANDLE job = ::CreateJobObjectW(nullptr, nullptr);
  if (job != nullptr) {
    JOBOBJECT_EXTENDED_LIMIT_INFORMATION limits = {};
    limits.BasicLimitInformation.LimitFlags =
        JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
    ::SetInformationJobObject(job, JobObjectExtendedLimitInformation, &limits,
                              sizeof(limits));
  }

  STARTUPINFOW startup = {};
  startup.cb = sizeof(startup);
  startup.dwFlags = STARTF_USESTDHANDLES;
  startup.hStdInput = ::GetStdHandle(STD_INPUT_HANDLE);
  startup.hStdOutput = ::GetStdHandle(STD_OUTPUT_HANDLE);
  startup.hStdError = ::GetStdHandle(STD_ERROR_HANDLE);
  for (HANDLE handle :
       {startup.hStdInput, startup.hStdOutput, startup.hStdError}) {
    if (handle != nullptr && handle != INVALID_HANDLE_VALUE) {
      ::SetHandleInformation(handle, HANDLE_FLAG_INHERIT, HANDLE_FLAG_INHERIT);
    }
  }

  PROCESS_INFORMATION process = {};
  if (!::CreateProcessW(executable.c_str(), command_line.data(), nullptr,
                        nullptr, TRUE, CREATE_SUSPENDED, nullptr, nullptr,
                        &startup, &process)) {
    fwprintf(stderr, L"Error: cannot start %ls (error %lu)\n",
             executable.c_str(), ::GetLastError());
    return 2;
  }
  if (job != nullptr) {
    ::AssignProcessToJobObject(job, process.hProcess);
  }
  ::ResumeThread(process.hThread);
  ::CloseHandle(process.hThread);

  ::WaitForSingleObject(process.hProcess, INFINITE);
  DWORD exit_code = 1;
  ::GetExitCodeProcess(process.hProcess, &exit_code);
  ::CloseHandle(process.hProcess);
  if (job != nullptr) {
    ::CloseHandle(job);
  }
  return static_cast<int>(exit_code);
}
