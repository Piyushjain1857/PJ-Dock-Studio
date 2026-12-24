# PJ Dock Studio — Original macOS Dock Feasibility Audit

**Date:** December 24, 2026  
**Project:** PJ Dock Studio (PJ Studio)  
**Audit Environment:** MacBook Air M4 (Apple Silicon, 16 GB RAM), macOS 27.2.1 (`26B131`), Swift 6.4.2 (`swift-tools-version: 6.0`), macOS SDK 27.2 (`MacOSX27.2.sdk`), System Integrity Protection (`enabled`)  
**Scope:** Audit-only investigation of customizing the **original Apple macOS Dock** (`/System/Library/CoreServices/Dock.app`) while preserving all existing Phase 1 files and without altering system state.

---

## 1. Executive Summary

PJ Dock Studio's Phase 1 foundation currently implements an **independent floating AppKit Dock (`NSPanel`)** alongside a 12-section native SwiftUI dashboard, async application discovery, launching, and local JSON persistence. However, the core product question for this audit is whether PJ Dock Studio can shift to **customizing the original Apple macOS Dock** (`com.apple.dock`)—similar to how users perceive DockFix—without unsupported system modifications.

### Core Findings

1. **Public macOS APIs do not support visual restyling of the original Apple Dock.**  
   macOS provides **zero** supported public APIs, `System Events` scripting properties, or `com.apple.dock` preference keys to alter the Apple Dock's background color, Liquid Glass material, custom transparency, blur radius, corner radius, item spacing, container height/width, custom hover magnification curves, or icon art inside the Dock process.
2. **DockFix itself does not restyle Apple's `Dock.app` process.**  
   Technical comparison against modern macOS Dock utilities confirms that **DockFix runs an independent user-space replacement Dock** (typically paired with auto-hiding Apple's native Dock), whereas legacy visual-theming tools like **cDock** required **disabling System Integrity Protection (SIP)** and injecting code directly into `/System/Library/CoreServices/Dock.app`—an approach that breaks across macOS releases and violates Apple Silicon platform security.
3. **Only behavioral and layout preferences of the original Apple Dock can be customized safely.**  
   Through Apple's official `System Events` **Dock Preferences Suite** (or, for non-sandboxed direct-distributed apps, `com.apple.dock` user defaults with backup/restore and a user-confirmed Dock restart), PJ Dock Studio can legitimately configure a bounded set of system Dock behaviors: icon base size, magnification on/off & max size, screen edge (`bottom`, `left`, `right`), auto-hide on/off, minimize effect, minimize-into-application, launch animation, running process indicators, recent apps visibility, and (via plist `persistent-apps` in non-sandboxed builds) spacer tiles or pinned app management.
4. **Recommendation:** Keep Phase 1's `DockPanel`, `DockEngine`, and `DockView` intact as an **optional Live Preview and/or Optional Floating Replacement Dock** rather than deleting them, and introduce a strictly separated **Apple Dock Preferences & Backup Engine** for safe, reversible customization of the original Dock.

---

## 2. Existing Project Architecture Analysis

The Phase 1 codebase (`35` files total across manifest, docs, `28` Swift source files, and `5` Swift Testing suites) uses a clean, modular, zero-dependency Swift 6 architecture:

- **Application Lifecycle (`App/`)**: Single-window SwiftUI `Window` scene (`"dashboard"`), menu bar commands, and an `NSStatusItem` menu bar utility ensuring the app remains accessible even when the dashboard window is closed.
- **State & Persistence (`Core/`)**: `@MainActor @Observable` `AppState.shared` coordinates `AppSettings` (clamped `Codable` config), `PersistenceManager` (atomic JSON at `~/Library/Application Support/PJ Dock Studio/settings.json` plus legacy `UserDefaults` migration), `ThemeManager` (`Midnight Glass`), and `TaskBag` (macOS 14-compatible structured task cancellation).
- **Application Catalog (`Applications/`)**: Non-blocking background discovery (`Task.detached`) reading `Info.plist` files across `/Applications`, `/Applications/Utilities`, `~/Applications`, `/System/Applications`, `/System/Applications/Utilities`, and `/System/Library/CoreServices/Finder.app`, plus live `NSWorkspace` running/frontmost tracking and launching/revealing/quitting.
- **Floating Dock (`Dock/`)**: Borderless non-activating `DockPanel` (`NSPanel`), `DockEngine` (`DockLayoutMetrics` + `DockItemResolver`), `DockView`, `DockItemView`, and `DockAnimation` rendering an independent Liquid Glass Dock bar with live running indicators, hover tooltips, launch bounce, and context menus.
- **Dashboard UI (`Views/`)**: 12-section `SidebarView` routing through `SettingsView` into 6 active Phase 1 views (`Overview`, `Dock`, `Applications`, `Appearance`, `Permissions`, `About PJ Dock Studio`) and 6 honest `RoadmapSectionView` placeholders with no fake controls.

**Architectural Assessment:** Everything in `Core/`, `Applications/`, and most of `Views/` is directly aligned with a native macOS Dock customization app. Only `Dock/` assumes PJ Dock Studio itself *draws* the primary Dock—and even that module doubles cleanly as an interactive in-app preview or optional replacement Dock mode.

### Authoritative Phase 1 Baseline & Scope Boundaries

- **Verified Baseline:** Swift 6 (`swift-tools-version: 6.0`), Swift Package Manager, macOS 14+ target, Apple Silicon M4, zero third-party dependencies, `swift build` succeeding with zero Swift warnings/errors, and all **11 Swift Testing unit tests passing across 5 suites** (`AppCatalogTests`, `AppSettingsTests`, `DockLayoutMetricsTests`, `PersistenceManagerTests`, `ThemeManagerTests`).
- **Critical Distinction:** The current `DockPanel`, `DockEngine`, and `DockView` implement an **independent floating `NSPanel` Dock**. They do **not** read, modify, style, or hook into Apple's original `/System/Library/CoreServices/Dock.app`.
- **Working Phase 1 Systems to Preserve:**
  1. Application discovery and launching (`AppCatalog`, `AppInfo`, `AppLauncher`).
  2. `AppState` and Swift `Observation` architecture.
  3. Settings persistence and legacy `UserDefaults` migration (`AppSettings`, `PersistenceManager`).
  4. `ThemeManager` (`Midnight Glass`).
  5. Dashboard and 12-section sidebar navigation (`DashboardView`, `SidebarView`, `SettingsView`, `Views/Components/*`).
  6. Existing read-only permission status checks (`PermissionsSectionView`).
  7. Existing 11 unit tests across 5 Swift Testing suites.
- **Phase 2 Features NOT Yet Implemented (Proposal Only):**
  - Persistent custom app pinning.
  - Drag-and-drop reordering.
  - Continuous neighbouring icon magnification.
  - Animation speed controls.
  - Dock edge positioning (`bottom` / `left` / `right` on the Dock).
  - Dock alignment (`start` / `center` / `end`).
  - Auto-hide behavior.
  - Multiple-display configuration.

---

## 3. File-by-File Audit

### Package, Documentation & App Entry

| File | Lines | Current Responsibility | Useful for Original Dock? | Reuse / Status Recommendation |
|---|---:|---|---|---|
| `Package.swift` | 21 | Swift 6.0 SPM manifest (`macOS 14+`, `PJDockStudio` executable + `PJDockStudioTests`). | Yes | **Reuse directly.** Add separate library target (`PJDockStudioCore`) only if testing or XPC helpers require it later. |
| `README.md` | 68 | Phase 1 documentation, build/test instructions, privacy scope, roadmap. | Yes | **Modify later** to clarify Original Apple Dock vs Optional Floating Dock mode. |
| `Sources/PJDockStudio/App/PJDockStudioApp.swift` | 43 | `@main` entry, `Window("PJ Dock Studio", id: "dashboard")`, menu bar `Dock` commands. | Yes | **Modify later** so `Dock` commands target Apple Dock actions and optional floating preview toggle. |
| `Sources/PJDockStudio/App/AppDelegate.swift` | 91 | Sets `.regular` activation policy, boots `AppState`, manages `NSStatusItem` menu. | Yes | **Reuse & extend** with Apple Dock quick-restore / profile actions in status menu. |

### Core Infrastructure (`Sources/PJDockStudio/Core/`)

| File | Lines | Current Responsibility | Useful for Original Dock? | Reuse / Status Recommendation |
|---|---:|---|---|---|
| `AppSettings.swift` | 144 | `Codable`, clamped settings (`showDock`, icon size, spacing, opacity, radius, theme, recent apps). | Partially | **Modify later.** Split into `AppleDockSettings` (system-supported keys) and `FloatingPreviewSettings` (optional floating dock/preview). |
| `AppState.swift` | 110 | `@MainActor @Observable` coordinator connecting persistence, theme, catalog, launcher, and DockEngine. | Yes | **Modify later** to coordinate `AppleDockController`, `DockBackupManager`, and `PermissionManager` alongside optional `DockEngine`. |
| `PersistenceManager.swift` | 74 | Atomic JSON persistence in Application Support + legacy `UserDefaults` migration. | Yes | **Reuse directly** and extend for storing Dock profiles and `com.apple.dock` pre-change backup snapshots. |
| `TaskBag.swift` | 32 | Thread-safe (`NSLock`) task cancellation container avoiding Swift 6 `isolated deinit` macOS 15.4+ requirement. | Yes | **Reuse directly.** |
| `ThemeManager.swift` | 63 | `StudioTheme` model and `Midnight Glass` theme definition. | Preview/Optional Dock only | **Keep as optional preview component.** Apple's `Dock.app` cannot load custom `StudioTheme` colors or glass tints. |

### Application Management (`Sources/PJDockStudio/Applications/`)

| File | Lines | Current Responsibility | Useful for Original Dock? | Reuse / Status Recommendation |
|---|---:|---|---|---|
| `AppInfo.swift` | 92 | `AppInfo`, `DiscoveredAppRecord`, `AppSourceLocation`, `AppCategoryFormatter`. | Yes | **Reuse directly** (essential for inspecting apps, matching `com.apple.dock` `persistent-apps`, and app management). |
| `AppCatalog.swift` | 243 | Async background app discovery across Applications/System/CoreServices + `NSWorkspace` running/frontmost tracking. | Yes | **Reuse directly.** Can later cross-reference discovered apps against Apple Dock pinned tiles. |
| `AppLauncher.swift` | 40 | `NSWorkspace.openApplication`, `activateFileViewerSelecting`, `NSRunningApplication.terminate`. | Yes | **Reuse directly** in Applications browser and preview cards. |

### Floating Dock Engine (`Sources/PJDockStudio/Dock/`)

| File | Lines | Current Responsibility | Useful for Original Dock? | Reuse / Status Recommendation |
|---|---:|---|---|---|
| `DockPanel.swift` | 31 | Borderless non-activating `NSPanel` with custom `constrainFrameRect`. | Optional Preview / Mode | **Keep as optional component.** Cannot alter Apple's `Dock.app`, but valuable if PJ Dock Studio offers an optional replacement Dock or floating preview. |
| `DockEngine.swift` | 223 | Panel lifecycle, `DockLayoutMetrics`, `DockItemResolver`, screen parameter observer. | Optional Preview / Mode | **Keep as optional component** (disable by default if Original Apple Dock mode is primary). |
| `DockView.swift` | 104 | SwiftUI floating glass bar using `VisualEffectView`, divider, and item views. | Optional Preview / Mode | **Keep as optional preview/floating component.** |
| `DockItemView.swift` | 117 | Dock icon rendering, hover lift, tooltip pill, launch bounce, running indicator, context menu. | Optional Preview / Mode | **Keep as optional preview/floating component.** |
| `DockAnimation.swift` | 8 | Spring and tooltip animation constants. | Optional Preview / Mode | **Keep as optional preview/floating component.** |

### Settings UI (`Sources/PJDockStudio/Views/`)

| File | Lines | Current Responsibility | Useful for Original Dock? | Reuse / Status Recommendation |
|---|---:|---|---|---|
| `DashboardView.swift` | 49 | Main split-view shell binding `SidebarView` and `SettingsView`. | Yes | **Reuse directly.** |
| `SidebarView.swift` | 234 | 12-section grouped sidebar (`Core`, `Modules`, `System`). | Yes | **Reuse & refine** section labels/badges to reflect Original Apple Dock capabilities honestly. |
| `SettingsView.swift` | 26 | Section router mapping `NavigationSection` to detail views. | Yes | **Reuse directly** and add Backup/Restore or Compatibility views as needed. |
| `Components/OverviewSectionView.swift` | 157 | Live Dock preview, metrics cards, quick settings, config summary. | Yes | **Modify later** to show live Apple Dock state (`autohide`, `tilesize`, `orientation`, `magnification`, backup status) + optional floating preview. |
| `Components/DockSectionView.swift` | 75 | Floating Dock toggles and Apple Dock coexistence notice. | Yes | **Modify later** to control Apple Dock behavioral settings + optional Floating Dock toggle. |
| `Components/ApplicationsSectionView.swift` | 193 | Searchable, filterable (`All`/`Running`/`Recent`) app list with Open/Finder/Quit actions. | Yes | **Reuse directly**; can add "Show in Apple Dock" status indicator in future phases. |
| `Components/AppearanceSectionView.swift` | 161 | Sliders for icon size, spacing, opacity, corner radius, and theme appearance. | Partially | **Modify later.** Separate Apple Dock supported dimensions (`tilesize`, `largesize`) from features only possible in Optional Floating Dock mode (opacity, corner radius, spacing, custom themes). |
| `Components/DockPreviewCard.swift` | 120 | Interactive miniature preview card of Dock icons and glass bar. | Yes | **Modify later** to simulate Apple Dock settings accurately (size, magnification preview, edge orientation, indicators) or preview optional floating mode. |
| `Components/PermissionsSectionView.swift` | 90 | Live read-only check of Accessibility (`AXIsProcessTrusted`) and Screen Recording (`CGPreflightScreenCaptureAccess`). | Yes | **Modify later** to also report Apple Events Automation permission (`System Events`) and sandbox/compatibility status. |
| `Components/AboutSectionView.swift` | 98 | App version, privacy philosophy, macOS/RAM diagnostics, Reveal Settings Folder button. | Yes | **Reuse directly.** |
| `Components/RoadmapSectionView.swift` | 163 | Honest status cards for unimplemented Phase 3–5 modules. | Yes | **Modify later** to align roadmap descriptions with verified macOS feasibility boundaries. |
| `Components/StatusMetricCard.swift` | 44 | Reusable metric summary card. | Yes | **Reuse directly.** |
| `Components/ViewStateAlias.swift` | 7 | `typealias ViewState<Value> = SwiftUI.State<Value>` for CLT SDK compatibility. | Yes | **Reuse directly.** |
| `Components/VisualEffectView.swift` | 25 | `NSViewRepresentable` wrapper around `NSVisualEffectView`. | Yes | **Reuse directly** for sidebar/surface translucency and optional preview. |

### Unit Tests (`Tests/PJDockStudioTests/`)

| File | Lines | Current Responsibility | Useful for Original Dock? | Reuse / Status Recommendation |
|---|---:|---|---|---|
| `AppSettingsTests.swift` | 56 | Tests clamping, partial JSON decoding, recent apps capping. | Yes | **Reuse & extend** for Apple Dock preference models. |
| `PersistenceManagerTests.swift` | 59 | Tests isolated JSON save/load/reset and `UserDefaults` migration. | Yes | **Reuse & extend** for backup snapshot persistence tests. |
| `AppCatalogTests.swift` | 131 | Tests synthetic `.app` discovery, deduplication, helper exclusion, category formatting, filtering. | Yes | **Reuse directly.** |
| `DockLayoutMetricsTests.swift` | 44 | Tests `DockLayoutMetrics` and `DockItemResolver`. | Optional Preview / Mode | **Keep** while `DockEngine` remains present. |
| `ThemeManagerTests.swift` | 13 | Tests `Midnight Glass` theme resolution/fallback. | Optional Preview / Mode | **Keep** while `ThemeManager` remains present. |

---

## 4. Original Apple Dock Customization Feasibility Matrix

Classification legend:
- **SUPPORTED**: Officially documented public Apple API or supported scripting interface (`System Events` `Dock Preferences Suite`, `AppKit`, `ApplicationServices`).
- **LIMITED**: Possible via user-domain `com.apple.dock` preferences or bundle metadata, subject to sandbox exclusions, `cfprefsd` / Dock restart (`killall Dock`), SSV read-only restrictions, or undocumented schema risk.
- **UNSUPPORTED**: Requires private SPIs (`_CoreDock*`), undocumented behavior, or internal process assumptions.
- **NOT FEASIBLE**: Blocked by SIP / Signed System Volume / `arm64e` platform binary protection; cannot be achieved safely in a standard macOS app.

| Feature | Feasibility | API/Method | Limitations | Risk |
|---|---|---|---|---|
| **Auto-hide on/off** | **SUPPORTED** | `System Events` (`dock preferences.autohide`), or `com.apple.dock` `autohide` + Dock restart | `System Events` requires TCC Automation consent (`NSAppleEventsUsageDescription`). Direct plist write disallowed in App Sandbox. | **Low** — Official System Events property; fully reversible. |
| **Base icon size** | **SUPPORTED** | `System Events` (`dock preferences.dock size`, `0.0–1.0`), or `com.apple.dock` `tilesize` (`16–128` px) | `System Events` uses normalized `0.0–1.0` scale; `tilesize` direct write requires `killall Dock`. | **Low** — Official setting; reversible. |
| **Magnification on/off & max size** | **SUPPORTED** | `System Events` (`magnification`, `magnification size`), or `com.apple.dock` `magnification` & `largesize` | Only toggle + max size; magnification curve/trigger radius cannot be customized. | **Low** — Official setting; reversible. |
| **Dock position (`bottom`, `left`, `right`)** | **SUPPORTED** | `System Events` (`dock preferences.screen edge`), or `com.apple.dock` `orientation` | Only `bottom`, `left`, `right` supported; top edge is not supported. | **Low** — Official setting; reversible. |
| **Minimize effect (`genie`, `scale`) & minimize into app** | **SUPPORTED** | `System Events` (`minimize effect`, `minimize into application`), `com.apple.dock` `mineffect`, `minimize-to-application` | `suck` effect exists in `Dock` binary strings as an undocumented `mineffect` value, not in `System Events` enum. | **Low** (`genie`/`scale`) / **Medium** (`suck` undocumented). |
| **Launch bounce animation, running dots, recents** | **SUPPORTED** | `System Events` (`animate`, `show indicators`, `show recents`), `com.apple.dock` `launchanim`, `show-process-indicators`, `show-recents` | Only boolean toggles; dot color/shape/position and bounce physics cannot be styled. | **Low** — Official settings; reversible. |
| **Auto-hide delay & reveal speed** | **LIMITED** | `com.apple.dock` `autohide-delay`, `autohide-time-modifier` + `killall Dock` | Verified present in `Dock` binary strings, but **not** exposed in `System Events` or System Settings UI; requires non-sandboxed `cfprefsd`/defaults write + Dock restart. | **Medium** — Undocumented preference keys; Apple may change or ignore in future macOS updates. |
| **Running-only mode (`static-only`)** | **LIMITED** | `com.apple.dock` `static-only` boolean + `killall Dock` | Not exposed in `System Events`; hides all pinned non-running tiles until reverted; requires non-sandboxed plist write + Dock restart. | **Medium** — Disruptive UX if user forgets state; must back up and restore. |
| **Read/click existing Apple Dock items** | **LIMITED** | Accessibility API (`AXUIElementCreateApplication` on `com.apple.dock` + `AXIsProcessTrusted()`) | Requires Accessibility TCC permission; read/press/menu actions only—cannot restyle or reliably reorder tiles. | **Low–Medium** — Accessibility hierarchy can vary slightly across macOS releases. |
| **Add/remove pinned apps or spacer tiles** | **LIMITED** | Edit `com.apple.dock` `persistent-apps` (`file-tile`, `spacer-tile`, `small-spacer-tile`, `flex-spacer-tile`) + `killall Dock` | Undocumented plist dictionary schema requiring security/bookmark `book` data for app tiles; disallowed in App Sandbox; Dock restart briefly interrupts windows/Spaces. | **High** — Corrupting `persistent-apps` resets or breaks pinned items; strict snapshot backup mandatory. |
| **Customizing PJ Dock Studio's own Dock tile** | **SUPPORTED** | `NSApp.dockTile` (`NSDockTile`, `badgeLabel`, `contentView`, `NSDockTilePlugIn`) | Applies **only** to PJ Dock Studio's own icon in the Apple Dock, never other apps or the Dock bar. | **Low** — Official AppKit API. |
| **Customizing individual app icons** | **LIMITED** | `NSWorkspace.shared.setIcon(_:forFile:options:)` | Fails on SSV-protected Apple apps (`/System/Applications/*`, `Finder.app`, Cryptex `Safari.app`); mutates `.app` icon globally across Finder/Spotlight, not just inside the Dock; disallowed/restricted in Sandbox. | **Medium–High** — Cannot theme system apps; global side effects on disk. |
| **Dock alignment / corner pinning (`start`/`end`)** | **NOT FEASIBLE** | Legacy `com.apple.dock` `pinning` key / private `_CoreDockSetOrientationAndPinning` | Apple abandoned corner pinning in modern macOS; `Dock.app` aligns centered along edges regardless of `pinning` value. | **N/A** — Non-functional on macOS 14+. |
| **Background color, tint, blur, transparency, corner radius** | **NOT FEASIBLE** | None publicly exposed (`com.apple.dock` has no style keys; only global `Reduce Transparency` in System Settings) | `Dock.app` renders its own private SkyLight/CoreAnimation material layer; cannot be styled safely without code injection. | **Critical** if attempted via injection (requires disabling SIP, breaks notarization & Apple Silicon PAC). |
| **Dock width/height padding & icon spacing** | **NOT FEASIBLE** | None exposed | Computed internally by `Dock.app` based on `tilesize`, item count, and display geometry. | **Critical** if attempted via patching/injection. |
| **Custom hover magnification curve & animations** | **NOT FEASIBLE** | None exposed | Only binary `magnification` toggle + `largesize` cap are supported. | **Critical** if attempted via injection. |
| **Direct `Dock.app` theming / patching / dylib injection** | **NOT FEASIBLE** | Code injection (`DYLD_INSERT_LIBRARIES`, Mach injection, binary patching — e.g. legacy cDock) | Blocked by SIP, Signed System Volume (SSV), Apple Code Signing (`Platform identifier=27`), and `arm64e` pointer authentication. | **Critical** — Violates security rules, requires `csrutil disable`, breaks on macOS updates. |

---

## 5. Supported macOS APIs and Limitations

### A. `System Events` — Official `Dock Preferences Suite`
Verified directly in `/System/Library/CoreServices/System Events.app/Contents/Resources/SystemEvents.sdef` (`lines 229–276`) on macOS 27.2.1:
- **Properties exposed:** `animate`, `autohide`, `dock size` (`0.0...1.0`), `autohide menu bar`, `double click behavior` (`minimize`/`off`/`zoom`), `magnification`, `magnification size` (`0.0...1.0`), `minimize effect` (`genie`/`scale`), `minimize into application`, `screen edge` (`bottom`/`left`/`right`), `show indicators`, `show recents`.
- **Advantages:** Official Apple scripting interface; changes take effect **immediately** without killing/restarting `Dock.app`; works even when `NSAppleEventsUsageDescription` is declared and the user grants Automation consent.
- **Limitations:** Cannot control spacers, `persistent-apps`, `autohide-delay`, `autohide-time-modifier`, `static-only`, visual styling, themes, or custom icons. Also restricted in Mac App Store sandboxed apps (unless granted specific `com.apple.security.temporary-exception.apple-events`, which App Store Review generally rejects without narrow justification).

### B. `com.apple.dock` Preference Domain (`CFPreferences` / `defaults`)
Verified via `defaults read com.apple.dock` and `Dock` binary string inspection:
- Stored at `~/Library/Preferences/com.apple.dock.plist` and cached in memory by `cfprefsd`.
- **Key limitation 1 (Restart Required):** Writing `com.apple.dock` keys directly does **not** dynamically notify the running `Dock.app` process for most keys; applying changes reliably requires terminating `Dock` (`NSRunningApplication` terminate or `killall Dock` so `launchd` respawns it), causing a brief visual disappearance of the Dock and interrupting active Spaces/minimized transitions.
- **Key limitation 2 (Sandbox Exclusion):** Sandboxed apps (`com.apple.security.app-sandbox`) are redirected to their own container (`~/Library/Containers/<bundleID>/Data/Library/Preferences/`) and cannot write `com.apple.dock` or terminate `com.apple.dock`. Modifying `com.apple.dock` requires **direct (non-sandboxed, Developer ID signed & notarized) distribution**.

### C. AppKit Public APIs (`NSDockTile`, `NSWorkspace`, `NSScreen`, `NSApplication.PresentationOptions`)
Verified in `MacOSX27.2.sdk` AppKit headers:
- **`NSDockTile` (`NSDockTile.h`)**: Only customizes **PJ Dock Studio's own** tile (`NSApp.dockTile`) or window mini-tiles (`NSWindow.dockTile`). Cannot modify other applications' tiles or the Dock background.
- **`NSApplication.PresentationOptions` (`NSApplication.h:135–139`)**: `.autoHideDock` and `.hideDock` **only apply while PJ Dock Studio is the active frontmost application**. Switching to Safari or Finder immediately restores the Apple Dock. It is **not** a global Dock hider.
- **`NSWorkspace.setIcon(_:forFile:options:)`**: Writes custom icon metadata onto user-writable files/bundles (e.g., third-party apps in `/Applications`), **fails** on SSV-protected system apps (`/System/Applications/*`, `Finder.app`, Cryptex `Safari.app`), and mutates icons globally across Finder/Spotlight rather than only inside the Dock.
- **`NSScreen.frame` vs `NSScreen.visibleFrame` & `NSWorkspace.accessibilityDisplayShouldReduceTransparency` (`NSAccessibility.h:100`)**: Read-only observation of screen space consumed by the Dock/menu bar and system transparency accessibility status.

### D. Accessibility API (`AXUIElement`)
Verified in `HIServices.framework/Headers/AXUIElement.h`:
- Requires `AXIsProcessTrusted()` (`Privacy & Security → Accessibility`).
- Can inspect `com.apple.dock` children (tile titles, positions, sizes, AXRole/AXSubrole) and perform `kAXPressAction` / `kAXShowMenuAction`.
- Cannot change visual appearance, glass material, spacing, corner radius, or tile order.

---

## 6. Unsupported Integration Risks

1. **Private `_CoreDock*` Symbols in `ApplicationServices.tbd`**:
   - Inspection of `ApplicationServices.tbd` (`lines 335–366`) shows symbols such as `_CoreDockSetAutoHideEnabled`, `_CoreDockSetMagnificationEnabled`, `_CoreDockSetMagnificationSize`, `_CoreDockSetOrientationAndPinning`, `_CoreDockSetEffect`, `_CoreDockAddFileToDock`, and `_CoreDockRemoveItem`.
   - **Risks:** No public headers exist in `ApplicationServices.framework/Headers/`. Using private SPIs guarantees Mac App Store rejection, risks crashes or silent no-ops across macOS updates (note `_CoreDockSetOrientationAndPinning` already ignores pinning), and bypasses standard scripting/preference contracts. **Do not use.**
2. **Process Injection / Patching (`Dock.app`)**:
   - `codesign -dvv` and entitlement inspection confirm `/System/Library/CoreServices/Dock.app` is an Apple-signed `arm64e` platform binary (`Platform identifier=27`, `Authority=macOS Software Signing`) holding sensitive private entitlements (`com.apple.private.skylight.universal-owner`, `com.apple.private.windowmanager`, `com.apple.private.tcc.allow`, `com.apple.private.xpc.launchd.job-manager`).
   - **Risks:** Blocked completely by SIP + SSV + PAC. Even if a user manually disables SIP, injecting code can crash WindowServer/Spaces/Mission Control/Desktop Wallpaper (all hosted or coordinated by `Dock.app`!). **Strictly forbidden.**
3. **Unbacked Mutation of `com.apple.dock` `persistent-apps` / Undocumented Keys**:
   - `persistent-apps` tiles contain binary macOS security/alias `book` payloads alongside `_CFURLString` and `bundle-identifier`. Writing malformed dictionaries or forcing `killall Dock` mid-edit can cause `Dock.app` to drop tiles or reset to defaults.
   - **Mitigation if used in non-sandboxed mode:** Always snapshot `com.apple.dock` before every change, validate plist structure, and require explicit user confirmation before restarting the Dock.

---

## 7. Permission Requirements

| Capability | Permission Required | Mechanism / Prompt | Recommendation |
|---|---|---|---|
| Local App Discovery (`AppCatalog`), `NSWorkspace.openApplication`, `NSScreen` | **None** | Standard user-space read access | Active in Phase 1; keep zero-prompt default. |
| Controlling Apple Dock via `System Events` | **Automation (Apple Events)** | `NSAppleEventsUsageDescription` in `Info.plist` + TCC prompt for `System Events` | Request **only** when the user explicitly toggles an Apple Dock setting using `System Events`. |
| Inspecting Apple Dock tile frames/children via Accessibility | **Accessibility** | `AXIsProcessTrustedWithOptions` (`System Settings → Privacy & Security → Accessibility`) | **Do not request** in Phase 1/2 unless a specific user-triggered feature strictly requires `AXUIElement`. |
| Direct `com.apple.dock` plist writes + `killall Dock` | **Non-sandboxed app** (Developer ID distribution) | Fails inside App Sandbox (`com.apple.security.app-sandbox`) | Distribute directly (notarized DMG) if offering direct `com.apple.dock` customization; never bypass sandbox controls. |
| Customizing third-party `.app` bundle icons via `NSWorkspace.setIcon` | File write permission (non-sandboxed or user-selected folder access) | Fails on SSV `/System` apps | Avoid or keep strictly opt-in for user-installed `/Applications` only, with icon backup. |
| Future Phase 4 Window Previews (`ScreenCaptureKit`) | **Screen Recording** | `CGRequestScreenCaptureAccess` | Keep deferred to Phase 4; never prompt until needed. |

---

## 8. Apple Silicon and macOS Compatibility

- **Hardware & Architecture (`arm64e`, M4 Apple Silicon):** Native Swift 6 (`arm64`) code runs cleanly at native speed. Apple's `Dock.app` is compiled as `arm64e arm64e.x1` with Pointer Authentication Codes (PAC) and platform binary enforcement, which permanently precludes runtime code injection while SIP is enabled.
- **macOS 14 Sonoma through macOS 27.2.1:**
  - `System Events` `Dock Preferences Suite` and `AXUIElement` APIs are stable across macOS 14+.
  - Signed System Volume (SSV) prevents modifying `/System/Applications/*` (including `Finder.app`, `System Settings.app`, and Cryptex-mounted `Safari.app`) across all macOS 11+ / 14+ versions.
  - `com.apple.dock` `pinning` has no effect on macOS 14+ and must not be exposed as a feature.
- **Command Line Tools Toolchain Note (Verified in Repo):**
  - On systems with Apple Command Line Tools (`MacOSX27.2.sdk`) without full Xcode, `@State` resolves to missing `SwiftUIMacros.StateMacro` and `XCTest.framework` is absent.
  - The existing codebase already handles this cleanly using `ViewStateAlias.swift` (`SwiftUI.State<Value>`), `TaskBag.swift` (avoiding `isolated deinit` macOS 15.4+ gate), and Swift `Testing` (`-plugin-path .../testing`). All future modules must preserve these patterns so `swift build` continues working cleanly on CLT and Xcode alike.

---

## 9. Reusable Existing Code

The majority of Phase 1 is immediately reusable without architectural waste:

1. **100% Reusable As-Is:**
   - `Core/PersistenceManager.swift`
   - `Core/TaskBag.swift`
   - `Applications/AppInfo.swift`, `AppCatalog.swift`, `AppLauncher.swift`
   - `Views/DashboardView.swift`, `SettingsView.swift`, `Components/StatusMetricCard.swift`, `Components/ViewStateAlias.swift`, `Components/VisualEffectView.swift`, `Components/AboutSectionView.swift`
   - `Tests/PJDockStudioTests/AppCatalogTests.swift`, `PersistenceManagerTests.swift`
2. **Reusable as Optional Preview / Secondary Replacement Dock Mode:**
   - `Dock/DockPanel.swift`, `DockEngine.swift`, `DockView.swift`, `DockItemView.swift`, `DockAnimation.swift`, `Core/ThemeManager.swift`, `Tests/PJDockStudioTests/DockLayoutMetricsTests.swift`, `ThemeManagerTests.swift`.
   - **Recommendation:** Do **not** delete these components. Convert `DockPanel` / `DockEngine` / `DockView` into an **explicitly opt-in "Floating Studio Dock (Replacement Mode)"** (just like DockFix!) and/or an **interactive Dock Preview surface** inside the Settings Dashboard. That way, users who want deep Liquid Glass theming, custom corner radius, transparency, and custom icon layout can enable PJ Dock Studio's floating Dock while auto-hiding Apple's Dock—while users who want only Apple's native Dock get safe Apple Dock controls.

---

## 10. Components Requiring Future Modifications

1. **`Core/AppSettings.swift` & `Core/AppState.swift`:**
   - Separate settings cleanly into:
     - `AppleDockProfileSettings` (size, magnification, position, auto-hide, minimize effect, indicators, recents, optional advanced timing keys).
     - `StudioDockSettings` (existing floating `NSPanel` dimensions, opacity, corner radius, spacing, theme—clearly labeled as Floating Dock Mode).
     - `DockMode` (`appleNativeOnly`, `floatingStudioDock`, `dualPreview`).
2. **`App/PJDockStudioApp.swift` & `App/AppDelegate.swift`:**
   - Update menu commands and `NSStatusItem` menu to expose Apple Dock mode, quick "Restore Original Dock Backup", and toggling optional Floating Dock mode.
   - Note: For `System Events` AppleScript support in a bundled release, `Info.plist` will require `NSAppleEventsUsageDescription`.
3. **`Views/Components/OverviewSectionView.swift`, `DockSectionView.swift`, `AppearanceSectionView.swift`, `DockPreviewCard.swift`, `PermissionsSectionView.swift`, `RoadmapSectionView.swift`:**
   - Clearly distinguish **Original Apple Dock Settings** (what macOS allows natively) from **Floating Dock Studio Settings** (where full transparency, blur, corner radius, and theme styling actually work).
   - Add **Backup & Restore** UI showing the saved pre-edit Apple Dock snapshot timestamp and a one-click **Restore Original Apple Dock** control.
   - Add **Automation permission** status check alongside Accessibility and Screen Recording in `PermissionsSectionView.swift`.

---

## 11. Recommended Future Architecture

*(Proposed blueprint only — not implemented in this audit.)*

```text
Sources/PJDockStudio/
├── App/                      # App entry, NSStatusItem, menu bar actions
├── Core/
│   ├── AppState.swift        # Central @Observable state coordinator
│   ├── AppSettings.swift     # Split AppleDockSettings + FloatingDockSettings
│   ├── PersistenceManager.swift
│   └── TaskBag.swift
├── AppleDock/                # NEW: Original Apple Dock Management Layer
│   ├── AppleDockCapabilities.swift   # Runtime OS/Sandbox/SIP/TCC feature detection
│   ├── AppleDockState.swift          # Read-only snapshot of live com.apple.dock state
│   ├── AppleDockController.swift     # Unified command router (System Events vs Defaults)
│   ├── SystemEventsBridge.swift      # Safe NSAppleScript/AE bridge for supported Dock suite
│   ├── DockDefaultsAdapter.swift     # Non-sandboxed CFPreferences + explicit Dock restart
│   └── DockBackupManager.swift       # Pre-edit plist snapshots & one-click Restore Defaults
├── Applications/             # Existing AppCatalog, AppInfo, AppLauncher (reused)
├── FloatingDock/             # Existing DockEngine, DockPanel, DockView (optional mode/preview)
├── Permissions/
│   └── PermissionManager.swift       # Read-only + on-demand checks (Automation, AX, ScreenCapture)
├── Profiles/                 # Saved Apple Dock & Workspace presets (JSON)
└── Views/                    # Native SwiftUI settings UI reflecting mode & capabilities
```

### Key Safety Guarantees in Proposed Architecture
1. **Backup Before First Write:** Before modifying any `com.apple.dock` key, `DockBackupManager` exports a timestamped copy of `~/Library/Preferences/com.apple.dock.plist` (or its read dictionary via `CFPreferencesCopyMultiple`) into `~/Library/Application Support/PJ Dock Studio/Backups/`.
2. **Explicit Restart Prompt:** Any setting requiring `Dock.app` restart (e.g., `autohide-delay` or spacer tiles) warns the user first and never silently kills `Dock` during slider drags; standard `System Events` changes (`autohide`, `dock size`, `magnification`, `screen edge`, `minimize effect`, `show indicators`, `show recents`) apply live with zero restart!
3. **Distribution & Compatibility Guard (`AppleDockCapabilities`):** Detects at runtime whether the app is sandboxed (`APP_SANDBOX_CONTAINER_ID` env var), SIP status, and macOS version, automatically hiding or explaining features unavailable under App Sandbox rather than failing silently.

---

## Migration Strategy: Floating Dock Architecture to Original Apple Dock Customization

*(Audit analysis only — no migration code has been implemented.)*

### 1. Components That Can Be Reused Unchanged
- `Applications/AppInfo.swift`, `Applications/AppCatalog.swift`, `Applications/AppLauncher.swift` — async application discovery, running/frontmost tracking, launching, Finder reveal, and quit actions remain directly applicable.
- `Core/PersistenceManager.swift` & `Core/TaskBag.swift` — atomic JSON persistence and macOS 14-compatible structured task cancellation stay untouched.
- `Views/DashboardView.swift`, `Views/SettingsView.swift`, `Views/Components/StatusMetricCard.swift`, `Views/Components/ViewStateAlias.swift`, `Views/Components/VisualEffectView.swift`, `Views/Components/AboutSectionView.swift` — native UI shell, helpers, and diagnostics remain unchanged.
- Existing unit tests for app catalog, persistence, and core settings bounds remain intact and serve as regression guards.

### 2. Components That Can Become Optional Preview (or Opt-In Replacement) Functionality
- `Dock/DockPanel.swift`, `Dock/DockEngine.swift`, `Dock/DockView.swift`, `Dock/DockItemView.swift`, `Dock/DockAnimation.swift` — instead of serving as the primary Dock on launch, these can be gated behind an optional toggle (or rendered solely as a **Live Preview / Optional Floating Studio Dock Mode**) while preserving all Phase 1 behavior if disabled by default.
- `Core/ThemeManager.swift` & `Views/Components/DockPreviewCard.swift` — `ThemeManager` cannot theme Apple's `Dock.app`, so it cleanly belongs to optional floating preview mode, while `DockPreviewCard` can be adapted to visually simulate Apple Dock settings (size, edge position, magnification toggle, running indicators) inside the dashboard.
- `Tests/PJDockStudioTests/DockLayoutMetricsTests.swift` and `ThemeManagerTests.swift` — remain active to cover the optional preview/floating module.

### 3. Components Requiring New Implementation
- **`AppleDockCapabilities`:** Runtime detection of macOS version, App Sandbox status, SIP status, and Automation (`System Events`) permission state.
- **`AppleDockState`:** Read-only reader inspecting current `com.apple.dock` preferences without mutating system state.
- **`SystemEventsBridge`:** Public Apple Events scripting controller for the 12 official `Dock Preferences Suite` properties (`autohide`, `dock size`, `magnification`, `magnification size`, `screen edge`, `minimize effect`, `minimize into application`, `animate`, `show indicators`, `show recents`, `autohide menu bar`, `double click behavior`).
- **`DockDefaultsAdapter` (Optional Non-Sandboxed Direct-Distribution Layer):** Safely handles `com.apple.dock` keys not exposed in `System Events` (such as `autohide-delay`, `autohide-time-modifier`, `static-only`, and `spacer-tile` insertion) with explicit user confirmation before restarting `Dock`.
- **`DockBackupManager`:** Pre-modification snapshot exporter and one-click **Restore Original Apple Dock** engine.
- **`PermissionManager` & Updated Views:** Add `Automation (System Events)` permission status alongside Accessibility/Screen Recording, separate Apple Dock controls from Floating Preview controls in `AppSettings`, `AppState`, `OverviewSectionView`, `DockSectionView`, and `AppearanceSectionView`, and add `NSAppleEventsUsageDescription` when packaged as a `.app` bundle.

### 4. Is a Safe Public-API-Based Original Dock Customization Architecture Realistically Possible?
- **Yes for behavioral and layout settings, No for visual styling/theming.**
- A **safe, public-API-based** architecture using `System Events` (`Dock Preferences Suite`) + read-only `UserDefaults(suiteName: "com.apple.dock")` / `CFPreferences` + `NSWorkspace` + `DockBackupManager` is realistically buildable without disabling SIP, patching `Dock.app`, or using private `_CoreDock*` symbols.
- However, it is fundamentally constrained to what Apple exposes: sizing, magnification toggle/max scale, edge placement (`bottom`, `left`, `right`), auto-hide, minimize effect/behavior, launch animation, running dots, and recent apps. It cannot alter Apple Dock visuals.

### 5. Functionality That Must Be Removed from an Original-Apple-Dock-Only Roadmap
If PJ Dock Studio commits **strictly** to customizing Apple's original Dock (and does **not** use an independent floating replacement Dock as the product):
- **Must Remove:**
  - Custom Apple Dock background colors, gradients, and Liquid Glass material themes (`Midnight Glass`, `Arctic`, `Neon`, `Studio` applied to `Dock.app`).
  - Adjustable Apple Dock background transparency, blur radius, and corner radius.
  - Custom Apple Dock container width/height padding and custom icon spacing.
  - Custom Apple Dock alignment / corner pinning (`start` / `end` — deprecated/ignored by macOS).
  - Custom hover magnification curves, custom spring animation speeds, and continuous neighbour-icon animation tuning on Apple's Dock.
  - Customizing system app icons (e.g., Finder, Safari, System Settings) on the Apple Dock (blocked by Signed System Volume; third-party `NSWorkspace.setIcon` also mutates `.app` bundles globally on disk rather than only inside the Dock).
  - Live desktop widgets embedded inside Apple's `Dock.app` bar and custom multi-window hover preview overlays attached natively to `Dock.app` tiles.

---

## 12. Phase 2 Implementation Roadmap

Assuming the project adopts a **Safe Original Apple Dock Customizer + Optional Floating Dock** architecture:

1. **Step 2.1 — Compatibility & Backup Foundation:**
   - Implement `AppleDockCapabilities` (read-only sandbox/OS/SIP detection) and `DockBackupManager` (atomic backup & restore of `com.apple.dock` snapshots in isolated Application Support directory).
2. **Step 2.2 — Read-Only Apple Dock Inspector (`AppleDockState`):**
   - Read current Apple Dock configuration (`UserDefaults(suiteName: "com.apple.dock")` / `CFPreferencesCopyAppValue`) safely without mutating anything, and display live Apple Dock status in `Overview` and `Dock`.
3. **Step 2.3 — Official `System Events` Bridge (`SystemEventsBridge`):**
   - Implement live, restart-free editing for the 11 official Apple `Dock Preferences Suite` properties (`autohide`, `dock size`, `magnification`, `magnification size`, `screen edge`, `minimize effect`, `minimize into application`, `animate`, `show indicators`, `show recents`), paired with `NSAppleEventsUsageDescription` in bundled configurations and graceful TCC denial handling.
4. **Step 2.4 — Optional Advanced `com.apple.dock` Controls (Non-Sandboxed Only, Explicit Apply):**
   - Gate `autohide-delay`, `autohide-time-modifier`, `static-only`, and safe `spacer-tile` insertion behind explicit user opt-in, automatic backup creation, and an explicit **"Apply & Restart Dock"** confirmation action (never auto-killing `Dock` on slider drag).
5. **Step 2.5 — Mode Selection & Optional Floating Dock Integration:**
   - Allow users to choose **Apple Native Dock Mode** (customizes Apple's Dock within macOS limits) or **PJ Floating Dock Mode** (uses Phase 1's `DockEngine`/`DockPanel`/`DockView` for full Liquid Glass themes, corner radius, transparency, and custom spacing—with optional reversible Apple Dock auto-hide toggle).

---

## 13. Testing Strategy

1. **Isolated Unit Tests (Swift `Testing`):**
   - Never read or write the developer's live `~/Library/Preferences/com.apple.dock.plist` inside automated tests.
   - Protocol-abstract `DockPreferenceStore` and `AppleScriptExecutor` so unit tests verify:
     - AppleScript command generation and escaping for `SystemEventsBridge`.
     - `DockBackupManager` snapshot creation, diffing, and full restore round-trips in `FileManager.default.temporaryDirectory`.
     - `AppleDockSettings` clamping/normalization (e.g., `dock size` `0.0...1.0` <-> `16...128 px` mapping).
     - `AppleDockCapabilities` gating when sandboxed vs non-sandboxed.
2. **Manual On-Device Integration Tests (MacBook Air M4):**
   - Verify live `System Events` prompt (`Automation`) appears only when first changing an Apple Dock control, and recovers cleanly if denied.
   - Verify each supported property updates the real Apple Dock without crashing or losing pinned tiles.
   - Verify **"Restore Original Dock"** accurately reverts every modified key back to the pre-audit backup.
   - Verify `swift build` and `swift test -Xswiftc -plugin-path -Xswiftc /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing` stay green at every milestone.

---

## 14. Final Recommendation

### Can PJ Dock Studio realistically customize the original Apple macOS Dock without unsupported system modifications?

**Partially — only for Apple's official behavioral and layout settings, NOT for visual styling, theming, glass transparency, blur, corner radius, or custom icons.**

Specifically:
- **YES (Supported & Safe):** You *can* build a clean, zero-hack utility that inspects the original Apple Dock, backs up its preferences, and adjusts **size, magnification, screen edge (`bottom`/`left`/`right`), auto-hide, minimize effect, minimize-into-app, launch animation, running indicators, and recent apps** using Apple's supported `System Events` interface (plus optional, non-sandboxed `com.apple.dock` spacer tiles and auto-hide timing with explicit user confirmation).
- **NO (Not Feasible Safely):** You **cannot** make the original Apple macOS Dock look like Midnight Glass, Arctic, or Neon, change its transparency/blur/corner radius, adjust internal icon spacing, pin it to screen corners, or swap system app icons inside the Apple Dock without disabling SIP and injecting code into `Dock.app`—which is unsafe, breaks across macOS updates, and violates Apple's platform security model.

### Strategic Product Decision for PJ Studio
That is precisely why **DockFix** itself renders an **independent floating replacement Dock** rather than patching `Dock.app`. For **PJ Dock Studio**, the strongest, most honest architecture is a **Dual-Mode Native Dock Studio**:
1. **Native Apple Dock Studio Mode** for users who want safe, reversible, backup-protected control over Apple's real Dock within macOS's official limits.
2. **Optional Floating Studio Dock Mode** (building directly on Phase 1's `DockEngine` / `DockPanel` / `DockView`) for users who want full Liquid Glass theming, transparency, corner radius, custom spacing, widgets, and workspace layouts without touching SIP or Apple's system binaries.
