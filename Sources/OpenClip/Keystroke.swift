import AppKit
import CoreGraphics

/// Posts synthetic keyboard events system-wide. Requires Accessibility permission.
enum Keystroke {

    // ANSI virtual key codes we need.
    static let kVK_C: CGKeyCode = 8
    static let kVK_V: CGKeyCode = 9
    static let kVK_X: CGKeyCode = 7

    static func send(keyCode: CGKeyCode, flags: CGEventFlags) {
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        let down = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
        let up = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        down?.flags = flags
        up?.flags = flags
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }

    /// Places `text` on the pasteboard and simulates Cmd+V after a short delay,
    /// giving focus a moment to return to the target app.
    static func paste(_ text: String) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(text, forType: .string)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
            send(keyCode: kVK_V, flags: .maskCommand)
        }
    }
}
