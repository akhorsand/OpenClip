# Contributing to OpenClip

Thanks for your interest in contributing!

## Getting started

1. Fork and clone the repo
2. `swift run` to build and launch (grant Accessibility permission to your
   terminal app the first time)
3. Make your changes on a feature branch
4. Open a pull request with a clear description of what and why

## Guidelines

- Keep the app dependency-free (AppKit + Foundation only) unless there's a
  strong reason otherwise
- Match the existing code style; prefer small, focused files
- Test on the oldest supported macOS (13) when possible
- For new built-in actions, consider whether it should instead be an example
  extension in `examples/` — built-ins should be broadly useful to everyone

## Reporting bugs

Open an issue with your macOS version, the app you were selecting text in,
and steps to reproduce. Selection reading is app-dependent (AX support varies
wildly), so the target app matters a lot.

## License

By contributing, you agree that your contributions are licensed under the MIT
License.
