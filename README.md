# Sony Hub
AirPods-style menu bar and Dynamic Island controls for Sony headphones on macOS.

![Sony Hub Demo](docs/demo.gif)

```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```

[![CI](https://github.com/gst537/SonyBridge/actions/workflows/ci.yml/badge.svg)](https://github.com/gst537/SonyBridge/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: macOS](https://img.shields.io/badge/Platform-macOS%2012%2B-lightgrey.svg)](https://apple.com/macos)
[![Release](https://img.shields.io/github/v/release/gst537/SonyBridge?color=emerald)](https://github.com/gst537/SonyBridge/releases)

---

## Features

### Connection HUD
<p align="center">
  <img src="docs/feature-hud-notch.png" width="100%" alt="Sony Hub Connection HUD" />
</p>

- Slides smoothly from the MacBook notch or top screen edge when headphones connect.
- Displays device model, connection status, and battery percentage.
- Hover expands to quick Noise Canceling, Ambient Sound, and Off buttons.

### Equalizer & Menu Bar Controls
<p align="center">
  <img src="docs/feature-10band-eq.png" width="100%" alt="Sony Hub Equalizer and Menu Bar Controls" />
</p>

- **10-Band Hardware EQ & Clear Bass**: Direct hardware DSP modulation for WH-1000XM6 (31Hz to 16kHz) with dedicated **Clear Bass** dynamic sub-bass control, and 5-band + Clear Bass for XM5/XM4.
- **Built-in Presets**: Flat, Cinema, BGM Focus, Concert Hall, Voice, Bass Boost, and custom user curves.
- **Menu Bar Popover**: Fast access to noise control, battery telemetry, and audio routing.
- **Option + Click**: Hold `⌥ Option` and click the menu bar icon to cycle Noise Canceling, Ambient Sound, and Off instantly.

### Bluetooth Multipoint & Mobile Coexistence
- Inspect paired devices and move audio routing between your Mac and phone.
- **Polite Channel Yielding**: Sony headphones allow only one active Bluetooth command socket at a time. Sony Hub detects when you open the official Sony Sound Connect app on iOS or Android and releases the socket automatically so your phone connects without errors.

---

## Keyboard Shortcuts

| Shortcut | Action | Scope |
| :--- | :--- | :--- |
| **`⌥ Option + Left Click`** | Cycle Noise Canceling → Ambient Sound → Off | Menu Bar Icon |
| **`⌃ ⌥ ⌘ A`** | Cycle Noise Canceling → Ambient Sound → Off | Global (System-wide) |
| **`⌃ ⌥ ⌘ V`** | Toggle Focus on Voice passthrough | Global (System-wide) |

*Global shortcuts use macOS Carbon Events and require no Accessibility permissions.*

---

## Supported Devices

| Model | 10-Band EQ | Clear Bass | ANC / Ambient (1–20) | Multipoint |
| :--- | :---: | :---: | :---: | :---: |
| **WH-1000XM6** | Yes | Yes (Hardware DSP) | Yes | Yes |
| **WH-1000XM5** | — (5-Band) | Yes | Yes | Yes |
| **WH-1000XM4** | — (5-Band) | Yes | Yes | Yes |
| **WH-1000XM3** | — (5-Band) | Yes | Yes | — |
| **WF-1000XM4 / XM5** | — (5-Band) | Yes | Yes | Yes |
| **LinkBuds Series** | — (5-Band) | Yes | Yes | Yes |

---

## Installation

### One-Command Setup
```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```

This installs `Sony Hub.app` directly to `/Applications` and launches it in your menu bar.

### Building from Source

Requirements: macOS 12.0+, Xcode 15+ Command Line Tools.

```bash
git clone --depth 1 https://github.com/gst537/SonyBridge.git
cd SonyBridge
./install.sh
```

---

## Architecture

```
┌────────────────────────────────────────────────────────┐
│             SwiftUI Presentation Layer                 │
│      ContentView  •  QuickControlsView  •  Theme       │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                  HeadphonesModel                       │
│    Observable ViewModel  •  Global Shortcuts  •  State │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                 HeadphonesBridge (Obj-C++)             │
│        IOBluetooth  •  Thread Boundary Marshalling     │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                    Headphones (C++)                    │
│   Sony RFCOMM Protocol Engine (Packet Framing & DSP)   │
└────────────────────────────────────────────────────────┘
```

---

## License & Credits

- Licensed under the [MIT License](LICENSE).
- Reverse-engineered Bluetooth protocol based on community research from [SonyHeadphonesClient](https://github.com/Plutoberth/SonyHeadphonesClient) and [SonyBridge](https://github.com/AmitRajput-Dev/SonyBridge).
- *Disclaimer: This project is an independent open-source utility and is not affiliated with, endorsed by, or associated with Sony Corporation.*
