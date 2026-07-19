import AppKit
import ApplicationServices

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var statusItem: NSStatusItem!
    private var monitor: SelectionMonitor!
    private let panel = PopupPanel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        requestAccessibilityIfNeeded()

        monitor = SelectionMonitor(
            onSelection: { [weak self] text, mouseLocation in
                guard let self else { return }
                let actions = ActionRegistry.shared.actions(for: text)
                guard !actions.isEmpty else { return }
                self.panel.show(actions: actions, text: text, near: mouseLocation)
            },
            onDismiss: { [weak self] in
                self?.panel.hide()
            }
        )
        monitor.start()
        ActionRegistry.shared.loadExtensions()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "cursorarrow.rays",
                                   accessibilityDescription: "OpenClip")
        }

        let menu = NSMenu()
        let toggle = NSMenuItem(title: "Enabled", action: #selector(toggleEnabled(_:)), keyEquivalent: "")
        toggle.state = .on
        menu.addItem(toggle)
        menu.addItem(NSMenuItem(title: "Open Extensions Folder",
                                action: #selector(openExtensionsFolder), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: "Reload Extensions",
                                action: #selector(reloadExtensions), keyEquivalent: ""))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit OpenClip",
                                action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    @objc private func toggleEnabled(_ item: NSMenuItem) {
        if item.state == .on {
            item.state = .off
            monitor.stop()
            panel.hide()
        } else {
            item.state = .on
            monitor.start()
        }
    }

    @objc private func openExtensionsFolder() {
        NSWorkspace.shared.open(ActionRegistry.extensionsDirectory)
    }

    @objc private func reloadExtensions() {
        ActionRegistry.shared.loadExtensions()
    }

    private func requestAccessibilityIfNeeded() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [key: true] as CFDictionary
        let trusted = AXIsProcessTrustedWithOptions(options)
        if !trusted {
            NSLog("OpenClip: waiting for Accessibility permission. Grant it in " +
                  "System Settings > Privacy & Security > Accessibility, then relaunch.")
        }
    }
}
