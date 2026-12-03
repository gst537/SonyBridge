# Contributing to SonyBridge

Thank you for your interest in contributing to **SonyBridge**! We welcome bug fixes, UI improvements, hardware protocol documentation, and support for additional Sony headsets.

---

## Quick Start & Development Setup

### Requirements
- macOS 12.0 (Monterey) or later
- Xcode 14+ (with Command Line Tools)
- A paired Sony Bluetooth headset (WH-1000XM6/XM5/XM4, WF-1000XM6/XM5/XM4, LinkBuds, CH/ULT/XB series)

### 1. Build and Run Locally
Open the project in Xcode:
```bash
open Client/macos/SonyHeadphonesClient.xcodeproj
```
Select the `SonyHeadphonesClient` scheme and press **⌘ + R** to run.

Alternatively, build and install to `/Applications/SonyBridge.app` from the command line:
```bash
./install.sh
```

### 2. Running Unit & Conformance Tests
Run the offline C++ protocol, golden vector, metamorphic, and macOS connector receive-buffer test suite:
```bash
bash Client/tests/run-macos.sh
```
All pull requests must pass `Client/tests/run-macos.sh` without regressions.

---

## Codebase Map

- `Client/macos/ContentView.swift`: Main window interface (Ambient Sound Control, Listening Modes, 10-band/5-band EQ, Devices, Settings).
- `Client/macos/QuickControlsView.swift`: Compact menu bar controls view.
- `Client/macos/MenuBarController.swift`: Status bar icon, global Carbon hotkeys, and Full Screen-safe `NSPanel` popover.
- `Client/macos/ConnectionHUDController.swift` & `ConnectionHUDView.swift`: Floating top-center Connection Notch HUD.
- `Client/macos/HeadphoneColorway.swift`: 24-model / 81-variant stock finish registry.
- `Client/macos/Theme.swift`: `Midnight Blue`, `Sony Signature`, and `Native Glass` design tokens & shared controls.
- `Client/macos/HeadphonesModel.swift`: Reactive `ObservableObject` state coordinator and debounced writes.
- `Client/macos/HeadphonesBridge.mm` & `MacOSBluetoothConnector.mm`: Objective-C++ `IOBluetoothRFCOMMChannel` bridge, serial command queue, and auto-reconnect.
- `Client/Headphones.cpp` & `Constants.h`: Portable C++ Sony V1/V2 protocol encoder/decoder.

---

## Submitting a Pull Request

1. Fork the repo and create a feature branch (`git checkout -b feat/my-improvement`).
2. Keep changes focused and minimal.
3. Run `bash Client/tests/run-macos.sh` and verify zero regressions.
4. Open a Pull Request referencing any related open issue.

