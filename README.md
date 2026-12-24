# PJ Dock Studio

A free, native macOS Dock and productivity environment. This repository currently contains the Phase 1 foundation.

## Phase 1 features

- Native SwiftUI settings dashboard
- Floating, translucent AppKit panel
- Application discovery in `/Applications`, `/System/Applications`, and `~/Applications`
- Launch discovered applications from the floating Dock
- Live icon-size setting shared between the dashboard and Dock
- No external dependencies

## Requirements

- macOS 14 Sonoma or later
- Xcode 15 or later (Xcode 16+ recommended)
- Swift 5.9+

## Open and run

1. Install Xcode from the Mac App Store if it is not installed.
2. Open Terminal and move into this folder:

   ```bash
   cd ~/Downloads/PJ-Dock-Studio
   ```

3. Open the Swift package in Xcode:

   ```bash
   open Package.swift
   ```

4. Select the `PJDockStudio` executable scheme and press **Run** (`⌘R`).

You can also build from Terminal after installing the Xcode command-line tools:

```bash
swift build
swift run
```

## Notes

- The floating Dock is an independent app panel. It does not patch or replace Apple's system Dock.
- The current app catalog is intentionally simple and scans the standard Applications folders. Pinned apps, running-app indicators, drag-and-drop, window previews and advanced positioning are planned for later phases.
- To quit the application, use **PJ Dock Studio → Quit PJ Dock Studio** from the macOS menu bar or press `⌘Q`.
- This is an early development build, not a signed/notarized release.

## Planned phases

1. Foundation: app shell, floating Dock, app discovery and launch.
2. Dock engine: pinning, drag/drop, positioning, magnification, hide/show behavior and display support.
3. Appearance and workspace: themes, icon packs, folders, profiles and persistence.
4. Intelligence: window previews, widgets, media controls and system monitoring.
5. Smart layer and release: launcher, optional AI providers, automation, accessibility, tests, signing and notarization.
