import AppKit

/// Watches global mouse events to detect when the user has likely selected text:
/// either a drag beyond a small threshold, or a double/triple click.
/// After detection, attempts to read the selection and reports it.
final class SelectionMonitor {

    private let onSelection: (String, NSPoint) -> Void
    private let onDismiss: () -> Void

    private var eventMonitors: [Any] = []
    private var mouseDownLocation: NSPoint = .zero
    private var running = false

    /// Minimum drag distance (points) to count as a selection gesture.
    private let dragThreshold: CGFloat = 4.0
    /// Delay before reading the selection, letting the app settle its AX state.
    private let readDelay: TimeInterval = 0.12

    init(onSelection: @escaping (String, NSPoint) -> Void,
         onDismiss: @escaping () -> Void) {
        self.onSelection = onSelection
        self.onDismiss = onDismiss
    }

    func start() {
        guard !running else { return }
        running = true

        addGlobal(.leftMouseDown) { [weak self] event in
            guard let self else { return }
            self.mouseDownLocation = NSEvent.mouseLocation
            self.onDismiss()
        }

        addGlobal(.leftMouseUp) { [weak self] event in
            guard let self else { return }
            let up = NSEvent.mouseLocation
            let dx = up.x - self.mouseDownLocation.x
            let dy = up.y - self.mouseDownLocation.y
            let dragged = (dx * dx + dy * dy).squareRoot() >= self.dragThreshold
            let multiClick = event.clickCount >= 2

            guard dragged || multiClick else { return }

            DispatchQueue.main.asyncAfter(deadline: .now() + self.readDelay) {
                guard self.running else { return }
                if let text = SelectionReader.currentSelection(), !text.isEmpty {
                    self.onSelection(text, up)
                }
            }
        }

        // Any of these gestures dismisses the popup.
        addGlobal(.scrollWheel) { [weak self] _ in self?.onDismiss() }
        addGlobal(.rightMouseDown) { [weak self] _ in self?.onDismiss() }
        addGlobal(.keyDown) { [weak self] _ in self?.onDismiss() }
    }

    func stop() {
        running = false
        for m in eventMonitors { NSEvent.removeMonitor(m) }
        eventMonitors.removeAll()
    }

    private func addGlobal(_ mask: NSEvent.EventTypeMask,
                           handler: @escaping (NSEvent) -> Void) {
        if let m = NSEvent.addGlobalMonitorForEvents(matching: mask, handler: handler) {
            eventMonitors.append(m)
        }
    }
}
