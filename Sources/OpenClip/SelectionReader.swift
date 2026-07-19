import AppKit
import ApplicationServices

/// Reads the currently selected text from whatever app has focus.
/// Strategy 1: ask the focused UI element for kAXSelectedText.
/// Strategy 2 (fallback): simulate Cmd+C into the pasteboard, read it, restore.
enum SelectionReader {

    static var allowClipboardFallback = true

    static func currentSelection() -> String? {
        if let text = axSelectedText(), !text.isEmpty {
            return text
        }
        if allowClipboardFallback {
            return clipboardFallback()
        }
        return nil
    }

    // MARK: - Accessibility path

    private static func axSelectedText() -> String? {
        let systemWide = AXUIElementCreateSystemWide()

        var focusedRef: CFTypeRef?
        let err = AXUIElementCopyAttributeValue(systemWide,
                                                kAXFocusedUIElementAttribute as CFString,
                                                &focusedRef)
        guard err == .success, let focusedRef else { return nil }
        let focused = focusedRef as! AXUIElement

        var selectedRef: CFTypeRef?
        let selErr = AXUIElementCopyAttributeValue(focused,
                                                   kAXSelectedTextAttribute as CFString,
                                                   &selectedRef)
        guard selErr == .success else { return nil }
        return selectedRef as? String
    }

    // MARK: - Clipboard fallback

    /// Saves the pasteboard, sends Cmd+C, reads the new contents, restores the
    /// original pasteboard. Synchronous with a short wait; only used when the
    /// AX path yields nothing (e.g. some Electron apps, terminals).
    private static func clipboardFallback() -> String? {
        let pb = NSPasteboard.general
        let savedItems = pb.pasteboardItems?.map { item -> NSPasteboardItem in
            let copy = NSPasteboardItem()
            for type in item.types {
                if let data = item.data(forType: type) {
                    copy.setData(data, forType: type)
                }
            }
            return copy
        } ?? []
        let savedChangeCount = pb.changeCount

        Keystroke.send(keyCode: Keystroke.kVK_C, flags: .maskCommand)

        // Wait briefly for the target app to service the copy.
        let deadline = Date().addingTimeInterval(0.30)
        while pb.changeCount == savedChangeCount && Date() < deadline {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.02))
        }

        var result: String? = nil
        if pb.changeCount != savedChangeCount {
            result = pb.string(forType: .string)
        }

        // Restore what was there before.
        pb.clearContents()
        if !savedItems.isEmpty {
            pb.writeObjects(savedItems)
        }
        return result
    }
}
