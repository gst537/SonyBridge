<p align="center">
  <img src="docs/social-preview.png" width="100%" alt="Sony Hub - Japanese Studio Audio Equipment Console for macOS" />
</p>

# Sony Hub

AirPods-style notch telemetry, menu bar quick controls, and studio hardware DSP equalizers for Sony headphones on macOS.

```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```

[![CI](https://github.com/gst537/SonyBridge/actions/workflows/ci.yml/badge.svg)](https://github.com/gst537/SonyBridge/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-333333.svg)](LICENSE)
[![Platform: macOS](https://img.shields.io/badge/Platform-macOS%2012%2B-333333.svg)](https://apple.com/macos)
[![Architecture: Universal](https://img.shields.io/badge/Arch-Apple%20Silicon%20%2F%20Intel-333333.svg)](https://github.com/gst537/SonyBridge/releases)

---

## Interactive Demo

<p align="center">
  <img src="docs/demo.gif" width="100%" alt="Sony Hub Live Interface Demo" />
</p>

---

## Aesthetic Styles & Themes

Sony Hub ships with three precision-crafted visual treatments inspired by high-fidelity Japanese audio equipment and modern macOS design language.

<p align="center">
  <img src="docs/themes-showcase.png" width="100%" alt="Sony Hub Theme Showcase: Studio Graphite, Signature Gold, Native Glass" />
</p>

| Theme | Inspiration | Acoustic Palette |
| :--- | :--- | :--- |
| **Studio Graphite** *(Default)* | Sony MDR-7506 studio monitoring gear | Anodized deep space gray (`#16161A`), matte borders, warm amber needle meters (`#D4A373`) |
| **Signature Gold** | Sony Signature Series (MDR-Z1R & NW-WM1ZM2) | Machined champagne brass (`#C5A880`), warm charcoal chassis (`#1C1A17`), luminous gold accents |
| **Native Glass** | Modern macOS translucent vibrancy | Frosted backdrop materials (`NSVisualEffectView`), pure white telemetry, micro-fine borders |

---

## Features

### Connection HUD & Notch Integration
<p align="center">
  <img src="docs/feature-hud-notch.png" width="100%" alt="Sony Hub Connection HUD sliding from MacBook notch" />
</p>

- **Dynamic Island for Mac**: Slides smoothly from the physical display notch (or center top screen on notchless Macs) the moment your headphones power on or connect.
- **Instant Telemetry**: Live battery percentage, acoustic mode icon, and model identification.
- **Hover Micro-Controls**: Expand the pill with cursor hover to switch between Active Noise Canceling, Ambient Passthrough, and Off without opening the app.

---

### Studio Hardware Equalizer
<p align="center">
  <img src="docs/feature-10band-eq.png" width="100%" alt="10-Band Graphic Equalizer Console with Knurled Faders and Spectrum Preview" />
</p>

- **10-Band Graphic Equalizer Rack**: Dedicated hardware DSP control for WH-1000XM6 across 10 precision acoustic centers: `31 Hz`, `63 Hz`, `125 Hz`, `250 Hz`, `500 Hz`, `1 kHz`, `2 kHz`, `4 kHz`, `8 kHz`, and `16 kHz`.
- **Legacy 5-Band + Clear Bass**: Automatic layout switching for WH-1000XM5, XM4, XM3, and LinkBuds with dedicated Clear Bass sub-bass drive (-10 to +10).
- **Factory Acoustic Presets**: Flat, Studio Bright, Warm Acoustic, Vocal Clarity, Bass Punch, and Speech.
- **Custom Hardware Slot**: Instant curve saving directly into headphone onboard memory (survives device disconnections).

---

### Menu Bar Popover & Quick Controls
<p align="center">
  <img src="docs/feature-quick-controls.png" width="380" alt="Menu Bar Quick Controls Popover" />
</p>

- **One-Click Sound Mode**: Switch ANC modes, ambient sound level (1–20), and Voice Focus in two clicks.
- **Device Multipoint Switcher**: View connected and paired devices; re-route audio stream without opening System Settings.
- **Polite Mobile Coexistence**: Detects when official Sony Sound Connect opens on iOS or Android and gracefully yields the RFCOMM socket to avoid command collisions.

---

## Global Shortcuts

All shortcuts use zero-overhead Carbon hotkeys that work system-wide without requiring macOS Accessibility or Input Monitoring permissions.

| Shortcut | Action | Scope |
| :--- | :--- | :--- |
| **`⌥ Option + Left Click`** | Cycle Noise Canceling → Ambient Sound → Off | Menu Bar Icon |
| **`⌃ ⌥ ⌘ A`** | Cycle Noise Canceling → Ambient Sound → Off | System-wide Hotkey |
| **`⌃ ⌥ ⌘ V`** | Toggle Voice Focus passthrough | System-wide Hotkey |

---

## Supported Devices

| Model | Equalizer Type | Clear Bass | Ambient Level (1–20) | Multipoint Management |
| :--- | :---: | :---: | :---: | :---: |
| **Sony WH-1000XM6** | **10-Band Graphic EQ** | Hardware DSP | 20 Steps + Voice Focus | Full Control |
| **Sony WH-1000XM5** | 5-Band Graphic EQ | Dynamic Sub | 20 Steps + Voice Focus | Full Control |
| **Sony WH-1000XM4** | 5-Band Graphic EQ | Dynamic Sub | 20 Steps + Voice Focus | Full Control |
| **Sony WH-1000XM3** | 5-Band Graphic EQ | Dynamic Sub | 20 Steps + Voice Focus | Audio Passthrough |
| **Sony WF-1000XM5 / XM4** | 5-Band Graphic EQ | Dynamic Sub | 20 Steps + Voice Focus | Full Control |
| **Sony LinkBuds / S / Fit** | 5-Band Graphic EQ | Dynamic Sub | 20 Steps + Voice Focus | Full Control |

---

## Installation

### Instant Binary Setup
```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```

Installs `Sony Hub.app` directly into `/Applications` and launches it in your menu bar.

### Building from Source

Prerequisites: macOS 12.0 Monterey or higher, Xcode Command Line Tools.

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
│    ContentView  •  QuickControlsView  •  Theme Engine  │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                  HeadphonesModel                       │
│    Observable State  •  Carbon Hotkeys  •  Debounce    │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                 HeadphonesBridge (Obj-C++)             │
│        IOBluetooth Runloop  •  Serial Command Queue     │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                    Headphones (C++)                    │
│   Sony RFCOMM Protocol Engine (Packet Framing & DSP)   │
└────────────────────────────────────────────────────────┘
```

---

## License & Acknowledgements

- Distributed under the [MIT License](LICENSE).
- Built with reverse-engineered Bluetooth protocol analysis from [SonyHeadphonesClient](https://github.com/Plutoberth/SonyHeadphonesClient) and [SonyBridge](https://github.com/AmitRajput-Dev/SonyBridge).
- *Disclaimer: Sony Hub is an independent open-source project and is not affiliated with, sponsored by, or endorsed by Sony Corporation.*
