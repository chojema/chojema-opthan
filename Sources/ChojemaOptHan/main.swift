import AppKit
import ServiceManagement

private func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let remapper = KeyRemapper()
    private var statusItem: NSStatusItem!
    private var retryTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "option", accessibilityDescription: "Chojema OptHan")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
        startWhenTrusted()
    }

    /// Keeps retrying until the user grants the Accessibility permission.
    private func startWhenTrusted() {
        if AXIsProcessTrusted(), remapper.start() {
            retryTimer?.invalidate()
            retryTimer = nil
        } else if retryTimer == nil {
            retryTimer = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in self?.startWhenTrusted() }
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        menu.addItem(info("Chojema OptHan \(version)"))
        if remapper.isRunning {
            menu.addItem(info(L("Running")))
        } else {
            menu.addItem(info(L("Waiting for Accessibility permission")))
            menu.addItem(action(L("Open Accessibility Settings…"), #selector(openAccessibilitySettings)))
        }
        menu.addItem(.separator())
        menu.addItem(info(L("Right Option: Korean/English")))
        menu.addItem(info(L("Right Option + H: Hanja")))
        menu.addItem(.separator())
        let login = action(L("Launch at Login"), #selector(toggleLaunchAtLogin))
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L("Quit Chojema OptHan"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    private func info(_ title: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        return item
    }

    private func action(_ title: String, _ selector: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: selector, keyEquivalent: "")
        item.target = self
        return item
    }

    @objc private func openAccessibilitySettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    @objc private func toggleLaunchAtLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            NSAlert(error: error).runModal()
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
