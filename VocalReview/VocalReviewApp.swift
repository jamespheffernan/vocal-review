import AppKit
import SwiftUI

@main
struct VocalReviewApp: App {
  @NSApplicationDelegateAdaptor(VocalReviewAppDelegate.self) private var appDelegate
  @State private var settingsStore: AppSettingsStore
  @State private var model: ReviewCanvasModel

  init() {
    let settingsStore = AppSettingsStore()
    _settingsStore = State(initialValue: settingsStore)
    _model = State(initialValue: ReviewCanvasModel.backendPrototype(settings: settingsStore.settings))
  }

  var body: some Scene {
    WindowGroup {
      ReviewCanvasView(model: model)
        .frame(minWidth: 860, idealWidth: 1180, minHeight: 620, idealHeight: 760)
    }
    .windowStyle(.titleBar)
    .defaultSize(width: 1180, height: 760)
    .commands {
      CommandMenu("Voice") {
        Button(model.micState == .listening ? "Stop Listening" : "Start Listening") {
          model.toggleVoiceTurn()
        }
        .keyboardShortcut("r", modifiers: .command)
        .disabled(!model.canToggleVoiceTurn)
      }
    }

    Settings {
      VocalReviewSettingsView(store: settingsStore) { settings in
        model = ReviewCanvasModel.backendPrototype(settings: settings)
      }
    }
  }
}

private final class VocalReviewAppDelegate: NSObject, NSApplicationDelegate {
  func applicationDidFinishLaunching(_ notification: Notification) {
    ensureReviewWindow()
  }

  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    if !flag {
      openReviewWindow()
    }
    return true
  }

  private func ensureReviewWindow() {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
      guard !Self.hasVisibleWindow else { return }
      Self.openReviewWindow()
    }
  }

  private func openReviewWindow() {
    Self.openReviewWindow()
  }

  private static var hasVisibleWindow: Bool {
    NSApp.windows.contains { window in
      window.isVisible && !window.isMiniaturized && window.canBecomeMain
    }
  }

  private static func openReviewWindow() {
    NSApp.sendAction(#selector(NSWindow.newWindowForTab(_:)), to: nil, from: nil)
  }
}
