// Self-check for RightOptionTracker; build.sh compiles and runs it before every build.
let right = RightOptionTracker.rightOptionKey
let h = RightOptionTracker.hKey

func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL: \(name)"); fatalError() }
}

var t = RightOptionTracker()
check(t.flagsChanged(keyCode: right, rightOptionDown: true) == .pass, "press passes")
check(t.flagsChanged(keyCode: right, rightOptionDown: false) == .toggle, "solo release toggles")

t = RightOptionTracker()
check(t.flagsChanged(keyCode: 58, rightOptionDown: false) == .pass, "left Option ignored")
check(t.flagsChanged(keyCode: 58, rightOptionDown: false) == .pass, "left Option never toggles")

t = RightOptionTracker()
_ = t.flagsChanged(keyCode: right, rightOptionDown: true)
check(t.key(keyCode: h, down: true, isRepeat: false) == .hanja, "Option+H is Hanja")
check(t.key(keyCode: h, down: true, isRepeat: true) == .suppress, "repeat suppressed")
check(t.key(keyCode: h, down: false, isRepeat: false) == .suppress, "H up suppressed")
check(t.flagsChanged(keyCode: right, rightOptionDown: false) == .pass, "no toggle after H")

t = RightOptionTracker()
_ = t.flagsChanged(keyCode: right, rightOptionDown: true)
check(t.key(keyCode: 35, down: true, isRepeat: false) == .pass, "other key passes")
check(t.flagsChanged(keyCode: right, rightOptionDown: false) == .pass, "no toggle after other key")

_ = t.flagsChanged(keyCode: right, rightOptionDown: true)
_ = t.flagsChanged(keyCode: 56, rightOptionDown: true)
check(t.flagsChanged(keyCode: right, rightOptionDown: false) == .pass, "no toggle after Shift")

_ = t.flagsChanged(keyCode: right, rightOptionDown: true)
t.mouseDown()
check(t.flagsChanged(keyCode: right, rightOptionDown: false) == .pass, "no toggle after click")

check(t.key(keyCode: h, down: true, isRepeat: false) == .pass, "plain H passes")
print("RightOptionTracker: OK")
