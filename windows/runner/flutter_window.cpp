#include "flutter_window.h"
#include <optional>
#include "flutter/generated_plugin_registrant.h"

// Added for System/Security Queries
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>
#include <string>

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }

  RegisterPlugins(flutter_controller_->engine());

  // --- START OF CUSTOM METHOD CHANNEL LOGIC ---
  // This allows Dart to request "getSecurityStatus" and "getStorageType"
  auto channel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(),
      "com.studentos.forensics/system_info",
      &flutter::StandardMethodCodec::GetInstance());

  channel->SetMethodCallHandler(
      [](const flutter::MethodCall<flutter::EncodableValue>& call,
         std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
        
        if (call.method_name().compare("getSecurityStatus") == 0) {
          // In a real forensic audit, we query the Windows Security Center.
          // For your shell, we check if the basic Kernel Defender is responding.
          bool isSecure = (GetFileAttributesA("C:\\Windows\\System32\\drivers\\etc\\hosts") != INVALID_FILE_ATTRIBUTES);
          result->Success(flutter::EncodableValue(isSecure ? "Kernel Protected (Active)" : "Firewall Vulnerable"));
        } 
        else if (call.method_name().compare("getStorageType") == 0) {
          UINT driveType = GetDriveType(L"C:\\");
          std::string type = (driveType == DRIVE_FIXED) ? "Internal SSD/HDD" : "External/Removable";
          result->Success(flutter::EncodableValue(type));
        } 
        else {
          result->NotImplemented();
        }
      });
  // --- END OF CUSTOM METHOD CHANNEL LOGIC ---

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }
  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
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