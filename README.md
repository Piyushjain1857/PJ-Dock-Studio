# PJ Dock Studio

A free, local-first, native macOS Dock and productivity application built by PJ Studio using Swift 6, SwiftUI, and AppKit.

## Phase 1 — Foundation (Implemented)

- **Modular Swift 6 Architecture**: Organized into `App`, `Core`, `Applications`, `Dock`, `Views`, and `Tests`.
- **Native Application Shell**:
  - 12-section sidebar navigation (`Overview`, `Dock`, `Applications`, `Appearance`, `Permissions`, `About PJ Dock Studio`, plus clearly labeled roadmap previews for upcoming Phase 3–5 modules)
  - Menu bar status item (`NSStatusItem`) and `Dock` menu commands for showing, hiding, and re-centering the Dock or reopening the Dashboard
  - Live `Midnight Glass` theme styling with Dark, Light, and System appearance modes
- **Floating Dock Engine (`NSPanel`)**:
  - Borderless, non-activating floating `NSPanel` across Spaces
  - Dynamic panel sizing and screen-parameter re-centering
  - Curated default macOS apps + live running app overflow separated by a vertical divider
  - Live running-app and frontmost-app indicator pills, hover tooltips, launch bounce feedback, and context menus (`Open / Activate`, `Show in Finder`, `Quit`)
- **Async Application Discovery & Launching**:
  - Background scanning of `/Applications`, `/Applications/Utilities`, `~/Applications`, `/System/Applications`, `/System/Applications/Utilities`, and `Finder.app` without blocking the UI
  - Search by name, bundle ID, or category; filter by `All`, `Running`, or `Recent`
  - Launch/activate, reveal in Finder, and quit actions via `NSWorkspace` and `NSRunningApplication`
- **Local JSON Persistence**:
  - Atomic settings persistence at `~/Library/Application Support/PJ Dock Studio/settings.json` with automatic migration from initial `UserDefaults` keys
- **Transparent Permissions Overview**:
  - Read-only inspection of Accessibility and Screen Recording permissions (zero elevated permissions required in Phase 1)

## Requirements

- macOS 14 Sonoma or later
- Swift 6.0+ (Xcode 16+ or Apple Command Line Tools)

## Build, Test, and Run

From the project root:

```bash
swift build
swift run
```

### Running Unit Tests

With full Xcode installed:

```bash
swift test
```

If using Apple Command Line Tools without full Xcode installed, pass the CLT `TestingMacros` plugin path:

```bash
swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing
```

You can also open `Package.swift` directly in Xcode and press **Run** (`⌘R`) or **Test** (`⌘U`).

## Notes & Privacy

- PJ Dock Studio does not patch or modify protected macOS system files, disable SIP, or use private APIs. Apple's built-in Dock remains untouched and recoverable.
- All settings are stored locally on disk. No accounts, analytics, or network requests are used.

## Roadmap

1. **Phase 1 — Foundation** *(Current)*: Modular shell, floating `NSPanel` Dock, async app catalog, launching, live dimension/glass settings, local persistence.
2. **Phase 2 — Dock Engine**: Pinning/unpinning, drag-and-drop reordering, continuous hover magnification, bottom/left/right positioning, auto-hide, multi-display targeting.
3. **Phase 3 — Appearance Studio**: Theme engine (`Midnight Glass`, `Arctic`, `Neon`, `Studio`), JSON theme import/export, live previews, profiles.
4. **Phase 4 — Productivity**: Window Intelligence (`ScreenCaptureKit` + Accessibility), modular widgets, app groups, workspaces.
5. **Phase 5 — Intelligence**: PJ Smart Launcher, global shortcuts, optional BYO-key AI provider abstraction, transparent automation rules.
6. **Phase 6 — Production**: Accessibility audit, performance profiling, DMG packaging, code signing, notarization, release.
