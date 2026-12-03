import AppKit
import Carbon.HIToolbox

/// Intercepts keyboard events through a session event tap and applies RightOptionTracker's decisions.
final class KeyRemapper {
    private static let marker: Int64 = 0x4F70_7448 // tags our own synthetic events
    private static let deviceRightOptionMask: UInt64 = 0x40 // NX_DEVICERALTKEYMASK

    private var tracker = RightOptionTracker()
    private var tap: CFMachPort?

    var isRunning: Bool { tap != nil }

    /// Returns false while the Accessibility permission is missing.
    func start() -> Bool {
        if tap != nil { return true }
        let types: [CGEventType] = [.keyDown, .keyUp, .flagsChanged, .leftMouseDown, .rightMouseDown, .otherMouseDown]
        let mask = types.reduce(CGEventMask(0)) { $0 | 1 << $1.rawValue }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap, eventsOfInterest: mask,
            callback: { _, type, event, refcon in
                Unmanaged<KeyRemapper>.fromOpaque(refcon!).takeUnretainedValue().handle(type, event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }
        self.tap = tap
        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
        return true
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) -> Unmanaged<CGEvent>? {
        let pass = Unmanaged.passUnretained(event)
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return pass
        }
        if event.getIntegerValueField(.eventSourceUserData) == Self.marker { return pass }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let action: RightOptionTracker.Action
        switch type {
        case .flagsChanged:
            action = tracker.flagsChanged(keyCode: keyCode,
                                          rightOptionDown: event.flags.rawValue & Self.deviceRightOptionMask != 0)
        case .keyDown, .keyUp:
            action = tracker.key(keyCode: keyCode, down: type == .keyDown,
                                 isRepeat: event.getIntegerValueField(.keyboardEventAutorepeat) != 0)
        default:
            tracker.mouseDown()
            action = .pass
        }

        // Synthetic keys are sent after the current event has been delivered.
        switch action {
        case .pass:
            return pass
        case .suppress:
            return nil
        case .hanja:
            // Option-Return is the Hanja conversion key of the macOS Korean input method.
            DispatchQueue.main.async { Self.post(keyCode: CGKeyCode(kVK_Return), flags: .maskAlternate) }
            return nil
        case .toggle:
            DispatchQueue.main.async { Self.toggleInputSource() }
            return pass
        }
    }

    /// With pressModifiers, the modifier key is also pressed and released around the key: without the
    /// release the system input source switcher stays on screen until the next modifier key.
    private static func post(keyCode: CGKeyCode, flags: CGEventFlags, pressModifiers: Bool = false) {
        let source = CGEventSource(stateID: .privateState)
        let capsLock = CGEventSource.flagsState(.hidSystemState).intersection(.maskAlphaShift)
        func send(_ key: CGKeyCode, down: Bool, flags: CGEventFlags, modifier: Bool = false) {
            guard let e = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: down) else { return }
            if modifier { e.type = .flagsChanged }
            e.flags = flags.union(capsLock)
            e.setIntegerValueField(.eventSourceUserData, value: marker)
            e.post(tap: .cghidEventTap)
        }
        let modifierKey = CGKeyCode(flags.contains(.maskControl) ? kVK_Control
            : flags.contains(.maskCommand) ? kVK_Command
            : flags.contains(.maskAlternate) ? kVK_Option : kVK_Shift)
        let wrap = pressModifiers && !flags.intersection([.maskControl, .maskCommand, .maskAlternate, .maskShift]).isEmpty
        if wrap { send(modifierKey, down: true, flags: flags, modifier: true) }
        send(keyCode, down: true, flags: flags)
        send(keyCode, down: false, flags: flags)
        if wrap { send(modifierKey, down: false, flags: [], modifier: true) }
    }

    /// Prefers the system shortcut, because selecting a Korean source through TIS is known to
    /// update the menu bar without switching the focused app's input on some macOS versions.
    private static func toggleInputSource() {
        if let (keyCode, flags) = previousInputSourceShortcut() {
            post(keyCode: keyCode, flags: flags, pressModifiers: true)
        } else {
            selectOtherInputSource()
        }
    }

    /// Keyboard Shortcuts > Input Sources > "Select the previous input source" (symbolic hot key 60).
    static func previousInputSourceShortcut() -> (CGKeyCode, CGEventFlags)? {
        let hotKeys = UserDefaults(suiteName: "com.apple.symbolichotkeys")?.dictionary(forKey: "AppleSymbolicHotKeys")
        guard let entry = hotKeys?["60"] as? [String: Any] else {
            return (CGKeyCode(kVK_Space), .maskControl) // never customized: system default
        }
        guard entry["enabled"] as? Bool == true,
              let p = (entry["value"] as? [String: Any])?["parameters"] as? [Int],
              p.count == 3, p[1] != 0xFFFF else { return nil }
        return (CGKeyCode(p[1]), CGEventFlags(rawValue: UInt64(p[2])))
    }

    private static func selectOtherInputSource() {
        let filter = [kTISPropertyInputSourceCategory as String: kTISCategoryKeyboardInputSource as String,
                      kTISPropertyInputSourceIsSelectCapable as String: true] as CFDictionary
        guard let sources = TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource] else { return }
        let wantKorean = !isKorean(TISCopyCurrentKeyboardInputSource().takeRetainedValue())
        if let target = sources.first(where: { isKorean($0) == wantKorean }) { TISSelectInputSource(target) }
    }

    private static func isKorean(_ source: TISInputSource) -> Bool {
        guard let p = TISGetInputSourceProperty(source, kTISPropertyInputSourceLanguages) else { return false }
        return (Unmanaged<CFArray>.fromOpaque(p).takeUnretainedValue() as? [String])?.first == "ko"
    }
}
