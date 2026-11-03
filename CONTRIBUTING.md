# Contributing to Sony Hub

Thank you for your interest in contributing to **Sony Hub**! We welcome bug fixes, UI improvements, hardware protocol documentation, and support for additional Sony headsets.

---

## ⚡ Quick Start & Development Setup

### Requirements
- macOS 12.0 (Monterey) or later
- Xcode 15+ (with Command Line Tools)
- A paired Sony Bluetooth headset (WH-1000XM6, XM5, XM4, LinkBuds, etc.)

### 1. Build and Run Locally
Open the project in Xcode:
```bash
open Client/macos/SonyHeadphonesClient.xcodeproj
```
Select the `SonyHeadphonesClient` scheme and press **⌘ + R** to run.

Alternatively, build from the command line:
```bash
./install.sh
```

### 2. Running Unit & Conformance Tests
We have a comprehensive test suite covering Sony RFCOMM packet framing, checksums, and model-specific golden fixtures:
```bash
cd Client/tests
./run-macos.sh
```
All pull requests must pass `./run-macos.sh` without regressions.

---

## 🧭 Codebase Map

- `Client/macos/ContentView.swift`: Main window interface (EQ sliders, listening modes, multipoint).
- `Client/macos/ConnectionHUDController.swift` & `ConnectionHUDView.swift`: AirPods-style Dynamic Island / notch HUD.
- `Client/macos/MenuBarController.swift`: Status bar menu icon, battery percentage, and quick actions.
- `Client/macos/HeadphonesModel.swift`: Reactive state coordinator and background event handlers.
- `Client/macos/HeadphonesBridge.mm`: Objective-C++ bridge wrapping Apple `IOBluetooth` RFCOMM channels.
- `Client/Headphones.cpp`: Pure C++ Sony protocol packet encoder/decoder.

---

## ⏱️ Response Time Commitment (24-Hour SLA)

We value your time. The maintainers aim to acknowledge and triage every new GitHub Issue and Pull Request **within 24 hours**.

---

## 🚀 Submitting a Pull Request

1. Fork the repo and create a feature branch (`git checkout -b feat/my-improvement`).
2. Keep changes focused and minimal.
3. Run `cd Client/tests && ./run-macos.sh` to ensure test passes.
4. Open a Pull Request referencing any related open issue.

