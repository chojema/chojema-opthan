/// Decides what to do with each keyboard event while tracking the right Option key.
struct RightOptionTracker {
    enum Action: Equatable { case pass, suppress, hanja, toggle }

    static let rightOptionKey: Int64 = 61
    static let hKey: Int64 = 4

    private var isDown = false
    private var chorded = false

    /// Right Option events are passed through so its other combinations keep working;
    /// a release with nothing pressed in between becomes a toggle.
    mutating func flagsChanged(keyCode: Int64, rightOptionDown: Bool) -> Action {
        guard keyCode == Self.rightOptionKey else {
            if isDown { chorded = true }
            return .pass
        }
        if rightOptionDown {
            isDown = true
            chorded = false
            return .pass
        }
        defer { isDown = false }
        return isDown && !chorded ? .toggle : .pass
    }

    mutating func key(keyCode: Int64, down: Bool, isRepeat: Bool) -> Action {
        guard isDown else { return .pass }
        chorded = true
        guard keyCode == Self.hKey else { return .pass }
        return down && !isRepeat ? .hanja : .suppress
    }

    /// A mouse click while the key is held (Option-click) cancels the toggle.
    mutating func mouseDown() {
        if isDown { chorded = true }
    }
}
