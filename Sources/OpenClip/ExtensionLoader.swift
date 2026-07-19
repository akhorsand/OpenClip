import AppKit

/// Loads user-defined actions from JSON files in the extensions directory.
///
/// Extension file format (one JSON object per .json file):
///
///   {
///     "name": "Translate",
///     "symbol": "globe",
///     "type": "url",
///     "url": "https://translate.google.com/?text={text}"
///   }
///
///   {
///     "name": "Speak",
///     "symbol": "speaker.wave.2",
///     "type": "shell",
///     "command": "say"
///   }
///
/// For "url" actions, `{text}` is replaced with the percent-encoded selection.
/// For "shell" actions, the command runs via /bin/zsh with the selection piped
/// to stdin and also available as $OPENCLIP_TEXT.
enum ExtensionLoader {

    private struct Spec: Decodable {
        let name: String
        let symbol: String?
        let type: String
        let url: String?
        let command: String?
    }

    static func load(from directory: URL) -> [ClipAction] {
        let fm = FileManager.default
        try? fm.createDirectory(at: directory, withIntermediateDirectories: true)

        guard let files = try? fm.contentsOfDirectory(at: directory,
                                                      includingPropertiesForKeys: nil)
        else { return [] }

        var result: [ClipAction] = []
        for file in files where file.pathExtension.lowercased() == "json" {
            guard let data = try? Data(contentsOf: file),
                  let spec = try? JSONDecoder().decode(Spec.self, from: data)
            else {
                NSLog("OpenClip: could not parse extension \(file.lastPathComponent)")
                continue
            }
            if let action = makeAction(from: spec) {
                result.append(action)
            }
        }
        return result
    }

    private static func makeAction(from spec: Spec) -> ClipAction? {
        let symbol = spec.symbol ?? "puzzlepiece.extension"
        switch spec.type {
        case "url":
            guard let template = spec.url else { return nil }
            return ClipAction(title: spec.name, symbol: symbol) { text in
                let q = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                let final = template.replacingOccurrences(of: "{text}", with: q)
                if let url = URL(string: final) {
                    NSWorkspace.shared.open(url)
                }
            }
        case "shell":
            guard let command = spec.command else { return nil }
            return ClipAction(title: spec.name, symbol: symbol) { text in
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/bin/zsh")
                process.arguments = ["-c", command]
                var env = ProcessInfo.processInfo.environment
                env["OPENCLIP_TEXT"] = text
                process.environment = env

                let stdin = Pipe()
                process.standardInput = stdin
                do {
                    try process.run()
                    stdin.fileHandleForWriting.write(Data(text.utf8))
                    stdin.fileHandleForWriting.closeFile()
                } catch {
                    NSLog("OpenClip: shell extension '\(spec.name)' failed: \(error)")
                }
            }
        default:
            return nil
        }
    }
}
