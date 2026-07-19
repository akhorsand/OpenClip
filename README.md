<p align="center">
  <img src="assets/icon.png" width="160" alt="OpenClip icon">
</p>

<h1 align="center">OpenClip</h1>

<p align="center">
  <b>Instant text actions for macOS — free and open source.</b><br>
  Select text in any app and a floating toolbar appears with one-click actions.
</p>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/platform-macOS%2013%2B-blue">
  <img alt="Language" src="https://img.shields.io/badge/language-Swift%205.9-orange">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-green">
</p>

---

## Features

- **Works everywhere** — appears on mouse text selection (drag or double-click) in any application
- **Built-in actions** — Copy, Cut, Paste, web Search, Open Link, dictionary Look Up, UPPER/lower case
- **Context-aware** — actions like *Open Link* only show when the selection is actually a URL
- **Extensible** — add your own actions with simple JSON files (open a URL template or run a shell command)
- **Lightweight** — a single small menu-bar app, no background services, no telemetry, no accounts

## Install

**Build from source** (no releases yet):

```sh
git clone https://github.com/artakhorsand/openclip.git
cd openclip
./scripts/make-app.sh
mv dist/OpenClip.app /Applications/
```

Launch OpenClip, then grant Accessibility permission in
**System Settings → Privacy & Security → Accessibility**. The permission is
required to read text selections and to send paste/cut keystrokes — that's the
same mechanism every utility in this category uses.

### Requirements

- macOS 13 Ventura or later
- Xcode Command Line Tools to build (`xcode-select --install`)

## Development

```sh
swift run
```

When running from the command line, macOS attributes the Accessibility
permission to your terminal app, so grant it to Terminal/iTerm during
development. Use `./scripts/make-app.sh` to produce a proper `.app` bundle
(with icon and `LSUIElement` so it stays out of the Dock).

## How it works

1. **Selection detection** — a global `NSEvent` monitor watches for mouse-up
   events that follow a drag or a multi-click.
2. **Reading the selection** — the focused UI element is asked for
   `kAXSelectedText` via the Accessibility API. If the app doesn't expose it
   (some Electron apps, terminals), OpenClip falls back to simulating ⌘C and
   restoring your previous pasteboard afterward.
3. **The popup** — a borderless, non-activating `NSPanel` at pop-up-menu
   window level, positioned near the cursor and dismissed by any click,
   scroll, or keypress elsewhere.
4. **Acting on text** — actions operate on the pasteboard, open URLs, or
   simulate keystrokes (⌘V/⌘X) to modify the selection in place.

## Extensions

Drop JSON files into `~/Library/Application Support/OpenClip/Extensions/`
(menu bar icon → *Open Extensions Folder*, then *Reload Extensions*).

**URL action** — `{text}` is replaced with the percent-encoded selection:

```json
{
  "name": "Translate",
  "symbol": "globe",
  "type": "url",
  "url": "https://translate.google.com/?sl=auto&tl=en&text={text}"
}
```

**Shell action** — runs via `/bin/zsh`; the selection is piped to stdin and
exported as `$OPENCLIP_TEXT`:

```json
{
  "name": "Speak",
  "symbol": "speaker.wave.2",
  "type": "shell",
  "command": "say"
}
```

`symbol` is any [SF Symbol](https://developer.apple.com/sf-symbols/) name.
Ready-made examples live in [`examples/`](examples/).

## Roadmap

- [ ] Preferences window: toggle, reorder, and configure actions
- [ ] Per-app exclusion list
- [ ] Detect keyboard selections (shift+arrows), not just mouse
- [ ] Signed & notarized release builds via GitHub Actions
- [ ] Homebrew cask

## Contributing

Issues and pull requests are welcome — see
[CONTRIBUTING.md](CONTRIBUTING.md). Good first contributions: new example
extensions, per-app exclusions, or the preferences window.

## Privacy

OpenClip runs entirely on your Mac. It reads the text you select, acts on it
locally, and sends nothing anywhere. URL and shell extensions only contact the
services *you* configure. The Accessibility API refuses to read secure
(password) fields, so those are never captured.

## Acknowledgements

OpenClip is an independent, clean-room, open-source take on the
selection-popup concept popularized by commercial utilities on macOS. It
shares no code with, and is not affiliated with, any of them.

## License

MIT © 2026 [Arta Khorsand](https://github.com/artakhorsand) — see [LICENSE](LICENSE).
