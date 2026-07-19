import AppKit

/// A borderless, non-activating floating bar of action buttons that appears
/// near the mouse after a text selection.
final class PopupPanel {

    private var panel: NSPanel?
    private var currentText: String = ""

    func show(actions: [ClipAction], text: String, near screenPoint: NSPoint) {
        hide()
        currentText = text

        let stack = NSStackView()
        stack.orientation = .horizontal
        stack.spacing = 2
        stack.edgeInsets = NSEdgeInsets(top: 4, left: 6, bottom: 4, right: 6)

        for (i, action) in actions.enumerated() {
            let button = makeButton(for: action, tag: i)
            stack.addArrangedSubview(button)
        }
        self.actions = actions

        let effect = NSVisualEffectView()
        effect.material = .hudWindow
        effect.state = .active
        effect.wantsLayer = true
        effect.layer?.cornerRadius = 9
        effect.layer?.masksToBounds = true

        stack.translatesAutoresizingMaskIntoConstraints = false
        effect.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: effect.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: effect.trailingAnchor),
            stack.topAnchor.constraint(equalTo: effect.topAnchor),
            stack.bottomAnchor.constraint(equalTo: effect.bottomAnchor),
        ])

        let size = stack.fittingSize
        let p = NSPanel(contentRect: NSRect(origin: .zero, size: size),
                        styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered,
                        defer: false)
        p.isFloatingPanel = true
        p.level = .popUpMenu
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.hidesOnDeactivate = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.contentView = effect

        // Position centered above the mouse point, clamped to the screen.
        var origin = NSPoint(x: screenPoint.x - size.width / 2,
                             y: screenPoint.y + 14)
        if let screen = NSScreen.screens.first(where: { $0.frame.contains(screenPoint) })
            ?? NSScreen.main {
            let f = screen.visibleFrame
            origin.x = min(max(origin.x, f.minX + 4), f.maxX - size.width - 4)
            if origin.y + size.height > f.maxY {
                origin.y = screenPoint.y - size.height - 14 // flip below
            }
        }
        p.setFrameOrigin(origin)
        p.orderFrontRegardless()
        panel = p
    }

    func hide() {
        panel?.orderOut(nil)
        panel = nil
    }

    // MARK: - Buttons

    private var actions: [ClipAction] = []

    private func makeButton(for action: ClipAction, tag: Int) -> NSButton {
        let button = NSButton()
        button.bezelStyle = .regularSquare
        button.isBordered = false
        button.imagePosition = .imageOnly
        button.toolTip = action.title
        button.tag = tag
        button.target = self
        button.action = #selector(buttonClicked(_:))

        let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        if let image = NSImage(systemSymbolName: action.symbol,
                               accessibilityDescription: action.title)?
            .withSymbolConfiguration(config) {
            button.image = image
        } else {
            button.imagePosition = .noImage
            button.title = action.title
        }
        button.widthAnchor.constraint(equalToConstant: 34).isActive = true
        button.heightAnchor.constraint(equalToConstant: 28).isActive = true
        return button
    }

    @objc private func buttonClicked(_ sender: NSButton) {
        guard sender.tag < actions.count else { return }
        let action = actions[sender.tag]
        let text = currentText
        hide()
        // Small delay so the panel is gone before any synthetic keystrokes fire.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            action.perform(text)
        }
    }
}
