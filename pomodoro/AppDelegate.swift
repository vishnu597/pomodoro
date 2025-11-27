import SwiftUI
import AppKit
import Combine

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    var statusItem: NSStatusItem!
    var window: NSPanel!
    var viewModel = PomodoroViewModel()
    var cancellables = Set<AnyCancellable>()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Setup Status Item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.action = #selector(toggleWindow)
            button.target = self
        }
        
        // Observe ViewModel for Icon updates
        viewModel.$menuBarIcon
            .sink { [weak self] icon in
                if let button = self?.statusItem.button {
                    button.image = icon
                    // Fallback text if icon is nil (though logic ensures icon is generated)
                    if icon == nil {
                        button.title = self?.viewModel.timeString ?? "--:--"
                    } else {
                        button.title = ""
                    }
                }
            }
            .store(in: &cancellables)
        
        // Setup Window (Panel)
        let contentView = ContentView(viewModel: viewModel)
        
        window = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 400), // Height will adjust to content
            styleMask: [.borderless, .nonactivatingPanel, .hudWindow], // HUD style for floating look
            backing: .buffered,
            defer: false
        )
        
        window.contentView = NSHostingView(rootView: contentView)
        window.level = .floating
        window.isMovableByWindowBackground = true
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = true
        window.delegate = self
        
        // Configure ViewModel to show window when timer completes
        viewModel.showWindowOnCompletion = { [weak self] in
            self?.window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
        
        // Restore Position
        restoreWindowPosition()
    }
    
    @objc func toggleWindow() {
        if window.isVisible {
            window.orderOut(nil)
        } else {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
    
    func windowDidMove(_ notification: Notification) {
        saveWindowPosition()
    }
    
    private func saveWindowPosition() {
        let frameString = NSStringFromRect(window.frame)
        UserDefaults.standard.set(frameString, forKey: "windowPosition")
    }
    
    private func restoreWindowPosition() {
        if let frameString = UserDefaults.standard.string(forKey: "windowPosition") {
            let frame = NSRectFromString(frameString)
            window.setFrameOrigin(frame.origin)
        } else {
            // Center on screen if no saved position
            window.center()
        }
    }
}

class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool {
        return true
    }
    
    override var canBecomeMain: Bool {
        return true
    }
}
