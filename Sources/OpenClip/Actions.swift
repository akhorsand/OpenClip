import AppKit

/// A single action shown in the popup bar.
struct ClipAction {
    let title: String
    let symbol: String            // SF Symbol name
    let appliesTo: (String) -> Bool
    let perform: (String) -> Void

    init(title: String,
         symbol: String,
         appliesTo: @escaping (String) -> Bool = { _ in true },
         perform: @escaping (String) -> Void) {
        self.title = title
        self.symbol = symbol
        self.appliesTo = appliesTo
        self.perform = perform
    }
}

final class ActionRegistry {

    static let shared = ActionRegistry()

    static var extensionsDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory,
                                            in: .userDomainMask)[0]
        return base.appendingPathComponent("OpenClip/Extensions", isDirectory: true)
    }

    private var builtIns: [ClipAction] = []
    private var extensions: [ClipAction] = []

    private init() {
        builtIns = Self.makeBuiltIns()
    }

    func actions(for text: String) -> [ClipAction] {
        (builtIns + extensions).filter { $0.appliesTo(text) }
    }

    func loadExtensions() {
        extensions = ExtensionLoader.load(from: Self.extensionsDirectory)
    }

    // MARK: - Built-in actions

    private static func makeBuiltIns() -> [ClipAction] {
        var actions: [ClipAction] = []

        actions.append(ClipAction(title: "Copy", symbol: "doc.on.doc") { text in
            let pb = NSPasteboard.general
            pb.clearContents()
            pb.setString(text, forType: .string)
        })

        actions.append(ClipAction(title: "Cut", symbol: "scissors") { _ in
            Keystroke.send(keyCode: Keystroke.kVK_X, flags: .maskCommand)
        })

        actions.append(ClipAction(
            title: "Paste", symbol: "doc.on.clipboard",
            appliesTo: { _ in NSPasteboard.general.string(forType: .string) != nil },
            perform: { _ in
                Keystroke.send(keyCode: Keystroke.kVK_V, flags: .maskCommand)
            }))

        actions.append(ClipAction(title: "Search", symbol: "magnifyingglass") { text in
            let q = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            if let url = URL(string: "https://www.google.com/search?q=\(q)") {
                NSWorkspace.shared.open(url)
            }
        })

        actions.append(ClipAction(
            title: "Open Link", symbol: "safari",
            appliesTo: { Self.detectURL(in: $0) != nil },
            perform: { text in
                if let url = Self.detectURL(in: text) {
                    NSWorkspace.shared.open(url)
                }
            }))

        actions.append(ClipAction(
            title: "Look Up", symbol: "character.book.closed",
            appliesTo: { $0.count < 60 && !$0.contains("\n") },
            perform: { text in
                let q = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                if let url = URL(string: "dict://\(q)") {
                    NSWorkspace.shared.open(url)
                }
            }))

        actions.append(ClipAction(title: "UPPER", symbol: "textformat.size.larger") { text in
            Keystroke.paste(text.uppercased())
        })

        actions.append(ClipAction(title: "lower", symbol: "textformat.size.smaller") { text in
            Keystroke.paste(text.lowercased())
        })

        return actions
    }

    private static func detectURL(in text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.contains(" "), !trimmed.contains("\n") else { return nil }
        if trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") {
            return URL(string: trimmed)
        }
        // Bare domains like example.com/path
        if trimmed.contains("."),
           let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) {
            let range = NSRange(trimmed.startIndex..., in: trimmed)
            if let match = detector.firstMatch(in: trimmed, options: [], range: range),
               match.range == range, let url = match.url {
                return url
            }
        }
        return nil
    }
}
