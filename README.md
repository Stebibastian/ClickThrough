# ClickThrough

[![Download the latest release](https://img.shields.io/github/v/release/Stebibastian/ClickThrough?label=Download&color=orange&style=for-the-badge)](https://github.com/Stebibastian/ClickThrough/releases/latest/download/ClickThrough.zip)

A tiny macOS menu-bar app that gives you **Windows-style window activation**: a single left click on a background window brings it to the front **and** hits the button/menu item you clicked - in one click, no more "click once to focus, click again to act".

macOS deliberately swallows that first click (so you don't accidentally trigger a control in a window you only meant to focus). ClickThrough restores the one-click behaviour system-wide by watching the left mouse button through a global event tap: when you click a window that isn't the front app, it raises that window and activates the app while letting the click pass straight through to the control under the cursor.

Runs as a menu-bar agent (no Dock icon). Built in Swift/AppKit + SwiftUI on native macOS APIs - no third-party frameworks.

## Features

- **One-click activation** - click a background window and it comes forward while the click still lands on the control.
- **Menu-bar toggle** - flip the whole behaviour on/off from the menu-bar icon or in Settings.
- **Start at login** - optional, via the modern `SMAppService` login-item API.
- **Built-in updater** - checks GitHub Releases, shows what's new, downloads and relaunches. Optional auto-install.
- **Localised** - German, English, French, Spanish, Italian (follows the system language).

## Install

**One line in Terminal** - downloads the latest release, installs it to Applications, launches it:

```bash
curl -fsSL https://raw.githubusercontent.com/Stebibastian/ClickThrough/main/web-install.sh | bash
```

**Or manually:** download **`ClickThrough.zip`** from the [latest release](https://github.com/Stebibastian/ClickThrough/releases/latest), unzip, drag **ClickThrough.app** into `/Applications`, open it.

Either way, grant **Accessibility** on first launch - the app relaunches itself so a fresh process picks up the mouse tap reliably.

### Build from source instead

```bash
xcode-select --install   # once, if not already installed
git clone https://github.com/Stebibastian/ClickThrough.git
cd ClickThrough
./install.sh             # set up local signing + build + install + launch
```

`install.sh` does everything silently (its own signing keychain, no dialogs). To build a fresh notarised release zip yourself: `./make-release.sh`.

### First launch: grant permission

1. A prompt appears → **System Settings → Privacy & Security → Accessibility** → enable **ClickThrough**.
2. After enabling, the app **relaunches itself** so the event tap attaches reliably. If it doesn't relaunch: menu-bar icon → Quit, then open again.

## How it works

| File | Role |
|---|---|
| `ClickThroughEngine.swift` | Global `CGEventTap` on left-mouse-down; finds the window under the cursor, raises it via Accessibility, activates its app, passes the click through |
| `AppDelegate.swift` | Menu-bar icon, permission flow + self-relaunch, update wiring |
| `Settings.swift` / `SettingsView.swift` | Stored preferences + settings window (General, About) |
| `UpdateChecker.swift` | Lightweight GitHub-Releases update check |
| `Strings.swift` | All user-facing text in one place (localisation) |
| `install.sh` / `make-app.sh` / `make-release.sh` / `uninstall.sh` | Build, sign, install, release, uninstall |

## Limits & gotchas

- **Needs Accessibility** - a global mouse tap and raising other apps' windows both require it. That's also why this can't go on the Mac App Store (the sandbox forbids exactly these).
- **Behaviour varies slightly per app** - most buttons and links pass through cleanly; a few apps that build custom windows/menus may still eat the first click. Toggle it off from the menu bar if one app misbehaves.
- **Multi-window apps** - the specific window under the cursor is raised (matched by position), not just "the app's front window".

## Uninstall

```bash
./uninstall.sh
```

Removes the app, its preferences, the Accessibility (TCC) grant, the local signing keychain and build artefacts.

## Distribution

Like comparable tools (BetterTouchTool, Karabiner, Rectangle), ClickThrough lives **outside** the App Store because it needs a global event tap and Accessibility access. The proper path is **Developer ID + notarisation** (`make-release.sh`): `codesign --options runtime` → `xcrun notarytool submit` → `xcrun stapler staple` - a signed, notarised `.app` that runs on any Mac with no Gatekeeper warning.
