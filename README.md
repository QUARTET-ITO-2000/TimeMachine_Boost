# Time Machine Boost

> A macOS utility to toggle the low-priority disk I/O throttling used by Time Machine backups, with a real-time Time Machine log viewer.

**Languages:** English | [简体中文](README.zh-CN.md) | [Español](README.es.md)

## Overview

Time Machine backups are treated as low-priority I/O. macOS deliberately throttles them so backups do not slow down the work you are doing. This project gives you two small tools to control that throttle and watch what Time Machine is doing:

- a native macOS **GUI** with an on/off switch;
- a dependency-free **shell TUI/CLI** for terminals and scripts.

> ⚠️ Disabling the throttle can make the whole system feel slower while a backup is running. The setting is runtime-only and resets after you reboot. Keeping it permanently disabled is **not recommended**.

## How it works

macOS exposes the throttle through a kernel parameter:

| Value | Meaning |
| --- | --- |
| `debug.lowpri_throttle_enabled = 1` | System default: low-priority I/O throttling is enabled |
| `debug.lowpri_throttle_enabled = 0` | Boost mode: low-priority I/O throttling is disabled |

The value is applied at runtime and returns to the default after a reboot. This project never installs a permanent startup configuration.

## Features

### GUI

- Native system switch that reads and shows the real current state on launch.
- Toggles through the system administrator authorization dialog, then **reads the value back** to verify the change instead of assuming success.
- Fallback “read with administrator privileges” button when the value cannot be read directly.
- Dedicated log window that streams Time Machine logs in real time, with clear/autoscroll support. Closing the window stops the stream; the app keeps running.
- Touch Bar support on compatible MacBook Pro models, with the current state, boost action and refresh in the main window. It uses the same administrator authorization flow as the on-screen controls.
- Trilingual interface: English (default), 简体中文 and Español. Follows the system language and can also be chosen from the main window.
- No third-party dependencies.

### Shell

- Parameterized CLI: `--status`, `--on`, `--off`, `--toggle`.
- Interactive pure-shell TUI with state refresh, sudo credential management and a live log viewer.
- Language selection through `--lang en|zh|es`, `TIME_MACHINE_BOOST_LANG`, or locale variables (English fallback).
- Same kernel parameter and behavior as the GUI.

## Requirements

- macOS 13 or later (GUI developed and verified on macOS 26 / arm64)
- An administrator account (required when toggling)
- SwiftUI + AppKit for the GUI; no third-party dependencies
- Interface languages: English, 简体中文, Español

## Usage

### GUI

```sh
open TimeMachineBoost.app
```

1. The switch shows the current state after launch.
2. Toggling opens the macOS administrator authorization dialog; after approval, the app changes the value and verifies it by reading it back.
3. Click **Real-time logs…** to open the log window. If no backup is running there is usually no new output; run `tmutil startbackup` to trigger one.
4. Closing the log window stops the stream. Open it again from the main window to start a fresh stream.
5. Use the **Language** menu at the bottom of the window to switch the interface language (English, 简体中文, Español). The app restarts after confirmation.

> In this prototype every toggle asks for administrator authorization. An “authorize once, toggle many times” flow requires a privileged LaunchDaemon helper.

### Shell

```sh
chmod +x boost_time_machine_tui.sh
./boost_time_machine_tui.sh              # interactive TUI
./boost_time_machine_tui.sh --status     # read state only, no sudo prompt
./boost_time_machine_tui.sh --on         # enable boost (value 0)
./boost_time_machine_tui.sh --off        # restore default (value 1)
./boost_time_machine_tui.sh --toggle     # toggle directly
./boost_time_machine_tui.sh --help
./boost_time_machine_tui.sh --lang es    # run in Spanish
TIME_MACHINE_BOOST_LANG=zh ./boost_time_machine_tui.sh --status
```

Language precedence: `--lang` > `TIME_MACHINE_BOOST_LANG` > `LC_ALL`/`LC_MESSAGES`/`LANG` > English.

TUI shortcuts:

| Key | Action |
| --- | --- |
| `Space` / `T` | Toggle boost |
| `O` | Enable boost |
| `D` | Restore default |
| `R` | Refresh state |
| `A` | Refresh sudo authorization |
| `L` | Stream Time Machine logs (any key returns) |
| `Q` | Quit |

## Building from source

No third-party dependencies; only the Xcode Command Line Tools are required.

```sh
cd App
sh build.sh                 # creates App/TimeMachineBoost.app
sh build.sh /tmp/dist       # or pass an output directory
TMB_BUILD_MODE=debug sh build.sh /tmp/dist  # debug build (-Onone -g)
TMB_ARCHS="arm64 x86_64" sh build.sh /tmp/dist  # universal app
```

The GitHub Actions release workflow builds this universal variant for both Apple
Silicon and Intel Macs.

Verify the signature:

```sh
codesign --verify --deep --strict TimeMachineBoost.app
```

## Repository layout

```text
TimeMachineBoost/
├── README.md                 # English
├── README.zh-CN.md           # 简体中文
├── README.es.md              # Español
├── LICENSE                   # MIT
├── App/                      # native GUI
│   ├── Sources/              # SwiftUI application
│   │   ├── TimeMachineBoostApp.swift
│   │   ├── App/              # AppDelegate, scene identifiers
│   │   ├── Models/           # ThrottleState, LogStore, AppLanguage
│   │   ├── Services/         # TimeMachineManager, AuthorizationManager, LogStreamManager
│   │   ├── ViewModels/       # BoostViewModel
│   │   ├── Views/            # ContentView, StatusView, LogView
│   │   └── Localization/     # L10n bundle lookup
│   ├── Info.plist
│   ├── build.sh
│   └── Resources/            # Localizable.strings
│       ├── en.lproj
│       ├── zh-Hans.lproj
│       └── es.lproj
└── boost_time_machine_tui.sh # pure-shell TUI/CLI
```

## Code signing & distribution

- Release binaries are **ad-hoc signed only**. This project is **not** enrolled in the Apple Developer Program.
- The GUI is not Developer ID signed or notarized, so macOS may warn that the developer cannot be verified after downloading it.
- **Check the digest before opening anything.** Every release publishes `SHA256SUMS` next to the archive; verify it with `shasum -a 256 -c SHA256SUMS` (the digests of the archives published so far are also recorded in `RELEASE_CHECKSUMS.txt`).
- Once the digest matches, open the app: Control-click it and choose **Open**, or remove the quarantine attribute in Terminal:
  ```sh
  xattr -dr com.apple.quarantine /Applications/TimeMachineBoost.app
  ```
- If you intend to distribute the app publicly, you will need an Apple Developer account, a Developer ID Application certificate and notarization. Until then, treat release builds as personal/testing builds.
- The shell TUI/CLI does not require code signing.

## Permissions

| Action | What is needed |
| --- | --- |
| Read current state | Usually readable directly; restricted/sandboxed environments need the privileged read fallback |
| Change the value | Root. GUI runs `/usr/bin/osascript` with `administrator privileges`; the shell runs `/usr/bin/sudo` with `/usr/sbin/sysctl`. Both privileged programs are addressed by absolute path |
| Stream logs | `/usr/bin/log stream --predicate 'subsystem == "com.apple.TimeMachine"'`; normally no admin required |

## FAQ

### Closing the log window quits the app / crashes?

No. Closing the log window stops the stream; the app keeps running while a window is open. Reopening it from the main window starts a fresh stream. If you do see an unexpected exit, please attach the crash report.

### Why is there no “auto-enable after boot” option?

Deliberately omitted. That kernel parameter protects system responsiveness during backups, and keeping it disabled permanently is not recommended. A persistent version would need a LaunchDaemon plus an explicit risk warning in the UI.

### The toggle succeeded but the state did not change?

The app verifies the result by reading the value back after each change. If the readback fails, it reports “command executed but verification did not return the target value” instead of pretending the operation succeeded. Please confirm your macOS version still supports this parameter.

## Accessibility

The SwiftUI GUI carries VoiceOver labels, values and hints for its main controls, announces the results of Boost changes, refreshes, cancelled authorizations and failures, gives the live log view a name instead of announcing every line, and keeps its buttons readable when the text size grows. The accessibility text is localized in English, 简体中文 and Español.

Honest limit: this pass was written and reviewed by sighted developers. It was not tested by a screen-reader user and has not been audited against WCAG, so “no problems found during review” does not mean the app is fully accessible. If something gets in your way, please report the operation, the VoiceOver keystroke or the system setting involved.

## Version history

- **v0.6.3**: Added window-level Touch Bar controls for the main window and Universal release builds for Apple Silicon and Intel Macs. Release CI now validates all three localization files and runs on macOS 15.
- **v0.6.2**: Security fix in the shell TUI/CLI: `sysctl` and `sudo` are invoked from fixed absolute paths instead of being resolved through `PATH` (CWE-426, CWE-427). Release archives now ship with SHA-256 digests, and `.github/workflows/release.yml` builds and publishes releases from source.
- **v0.6.1**: Accessibility pass for the SwiftUI GUI (VoiceOver labels/values/hints, spoken results for Boost changes, refreshes, cancelled authorizations and failures, log viewer semantics, button layout at larger text sizes). Not verified with a screen-reader user.
- **v0.6.0**: The GUI was rewritten in Swift + SwiftUI (same features, authorization model and log behaviour; the switch now always reflects the real state).
- **v0.5.2**: Added the custom app icon.
- **v0.5.1**: Fixed the switch remaining disabled until “Refresh State” was clicked after launch.
- **v0.5**: Added an in-window language selector (English / 简体中文 / Español).
- **v0.4**: Trilingual UI (English default, 简体中文, Español) for the GUI and shell tools.
- **v0.3**: Fixed the crash when closing the log window; it now stops and hides instead.
- **v0.2**: Added the real-time Time Machine log window.
- **v0.1**: Initial GUI switch prototype.

## License

Released under the [MIT License](LICENSE).

Copyright © 2026 QUARTETTO D'ARCHI
