# XM6 Hub
AirPods-style menu bar and Dynamic Island controls for Sony headphones on macOS.

![XM6 Hub Demo](docs/demo.gif)

```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```

[![CI](https://github.com/gst537/SonyBridge/actions/workflows/ci.yml/badge.svg)](https://github.com/gst537/SonyBridge/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform: macOS](https://img.shields.io/badge/Platform-macOS%2012%2B-lightgrey.svg)](https://apple.com/macos)
[![Release](https://img.shields.io/github/v/release/gst537/SonyBridge?color=emerald)](https://github.com/gst537/SonyBridge/releases)

---

## ✨ Features

### 🏝️ Dynamic Notch / Island Connection HUD (AirPods-Style)
<p align="center">
  <img src="docs/feature-hud-notch.png" width="100%" alt="AirPods-Style Dynamic Island Connection HUD" />
</p>

- **Animated Drop-Down Pill**: Slides smoothly from the MacBook notch / top screen edge whenever your headphones connect.
- **Glanceable Telemetry**: Displays headphone artwork, device model, connected status, and real-time battery percentage.
- **Hover Expansion**: Expands on mouse hover into a quick control island with 1-tap **Noise Canceling**, **Ambient Sound**, and **Off** toggles, active Listening Mode badge, and an app launcher before auto-dismissing cleanly.
- **Configurable**: Toggle on/off or preview anytime from app Settings.

### 🎧 Listening Modes (Sound Connect Staging)
<p align="center">
  <img src="docs/feature-listening-modes.png" width="100%" alt="5 Dedicated Spatial Listening Modes" />
</p>

Five dedicated acoustic environments that dynamically tune the headset's hardware DSP and spatial surround processors:
- **Standard**: Natural reference stereo balance.
- **Cinema**: 360 Spatial acoustic stage, dialogue presence boost, and deep sub-bass rumble.
- **BGM Focus**: Sony cafe acoustic curve with gentle high-frequency roll-off (-3 dB at 8k/16k) and warm mids to eliminate ear fatigue during long hours of coding, reading, or deep work.
- **Concert Hall**: Expansive reverberant acoustics with dynamic presence and airy shimmer.
- **Voice & Speech**: High vocal clarity band lifted with sub-bass cut to eliminate low-end rumble for Zoom/Google Meet calls, podcasts, and audiobooks.

### 🎚️ Active Noise Canceling & Ambient Sound
- Instant 1-click switching between **Noise Canceling**, **Ambient Sound**, and **Off**.
- **20-Level Ambient Slider**: Precise microphone passthrough calibration.
- **Focus on Voice**: Isolates speech frequencies while letting background noise stay muted.

### 🎛️ Studio 10-Band Graphic Equalizer
<p align="center">
  <img src="docs/feature-10band-eq.png" width="100%" alt="Studio 10-Band Hardware DSP Equalizer Console" />
</p>

- **Native 10-Band Hardware Control**: Direct hardware DSP modulation for WH-1000XM6 (`31Hz`, `63Hz`, `125Hz`, `250Hz`, `500Hz`, `1kHz`, `2kHz`, `4kHz`, `8kHz`, `16kHz`).
- **Tuned Built-in Profiles**: *Flat*, *Cinema*, *BGM Focus*, *Concert Hall*, *Voice & Speech*, *Bass Boost*, *Excited (V-Shape)*, *Vocal*, *Treble*, and *Warm*.
- **Custom Preset Manager**: Save, name, manage, and delete unlimited personal EQ curves.
- **Automatic Fallback**: Gracefully adapts to 5-band + Clear Bass (-10...+10) on WH-1000XM5 and WH-1000XM4 headsets.

### 🔄 Smart Multipoint & Playback Routing
- Inspect all paired Bluetooth devices and their real-time connection status.
- **1-Click Playback Switching**: Seamlessly move active playback between your Mac and phone.
- **Pin to This Mac**: Lock audio playback to your computer to prevent unwanted mobile interruptions.

### 🤝 Polite Mobile Coexistence (Sony Sound Connect Friendly)
<p align="center">
  <img src="docs/feature-polite-coexistence.png" width="100%" alt="Polite Mobile Coexistence and Bluetooth RFCOMM Arbitration" />
</p>

- Automatically detects when the official Sony Sound Connect app opens on your phone.
- Politely yields the exclusive Bluetooth RFCOMM channel so your phone never encounters *"Unable to connect"* errors.
- Displays a clean *"Active on iPhone"* status card with a 1-click `[ Reconnect to Mac ]` button.

### ⚙️ Headset Hardware Controls & Telemetry
- **Launch at Login**: Optional 1-click toggle to automatically start XM6 Hub in your menu bar when your Mac boots up (using native Apple `SMAppService`).
- **DSEE Extreme**: Toggle Sony's AI audio upsampling engine.
- **Speak-to-Chat**: On/off toggle, plus an automatic disable-on-connect option to prevent dictation pauses.
- **Auto Power Off**: Configure sleep timers (*Off*, *5 min*, *30 min*, *1 hr*, *3 hr*, *When Taken Off*).
- **Adaptive Volume**: Background-noise-dependent loudness adjustment.
- **Live Telemetry**: Accurate battery percentage, charging indicators, active audio codec (LDAC / AAC / SBC), and firmware version.

### 🎨 Three Crafted Aesthetic Themes
- **Midnight Blue**: Deep navy and electric cobalt blue crafted to match the Midnight Blue XM6 finish.
- **Native Glass**: Dynamic macOS translucency utilizing native Apple system materials (`.regularMaterial`) that adapt seamlessly to Light and Dark mode.
- **Sony Signature**: Audiophile reference styling featuring pitch black OLED contrast and Walkman amber accents.

---

## ⌨️ Global Shortcuts & Menu Bar Quick Controls
<p align="center">
  <img src="docs/feature-menubar-quickcontrols.png" width="100%" alt="macOS Menu Bar Quick Controls & Shortcuts" />
</p>

Control your headset instantly from any application without clicking:

| Shortcut | Action | Scope |
| :--- | :--- | :--- |
| **`⌥ Option + Left Click`** | Instantly cycle **Noise Canceling** $\rightarrow$ **Ambient** $\rightarrow$ **Off** | Menu Bar Icon |
| **`⌃ ⌥ ⌘ A`** | Cycle **Noise Canceling** $\rightarrow$ **Ambient Sound** $\rightarrow$ **Off** | Global (System-wide) |
| **`⌃ ⌥ ⌘ V`** | Toggle **Focus on Voice** passthrough | Global (System-wide) |

*(Hotkeys are powered by macOS Carbon Events and require zero Accessibility or Input Monitoring permissions).*

---

## 🚀 Quick Installation

### One-Command Setup
Clone the repository and run the automated installer:
```bash
./install.sh
```
This will:
1. Compile the Release application bundle.
2. Sign the app with ad-hoc credentials.
3. Install it cleanly to `/Applications/XM6 Hub.app`.
4. Strip macOS quarantine attributes and launch the app.

---

## 🛠️ Manual Build (Xcode)

### Requirements
- macOS 12.0 (Monterey) or later
- Xcode 15+ with Command Line Tools

```bash
# Build Release binary
xcodebuild -project Client/macos/SonyHeadphonesClient.xcodeproj \
           -scheme SonyHeadphonesClient \
           -configuration Release \
           CONFIGURATION_BUILD_DIR="$PWD/build/Release" \
           build -quiet

# Copy to Applications
cp -R "build/Release/SonyHeadphonesClient.app" "/Applications/XM6 Hub.app"
```

---

## 🎧 Supported Devices

| Model | 10-Band EQ | 5-Band EQ + Clear Bass | ANC / Ambient (1–20) | Hardware Surround (VPT) | Multipoint |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **WH-1000XM6** | ✅ | — | ✅ | — (Acoustic DSP) | ✅ |
| **WH-1000XM5** | — | ✅ | ✅ | — (Acoustic DSP) | ✅ |
| **WH-1000XM4** | — | ✅ | ✅ | ✅ (VPT Presets) | ✅ |
| **WH-1000XM3** | — | ✅ | ✅ | ✅ (VPT Presets) | — |
| **WF-1000XM4 / XM5** | — | ✅ | ✅ | — | ✅ |
| **LinkBuds Series** | — | ✅ | ✅ | — | ✅ |

---

## 🏗️ Architecture

```
┌────────────────────────────────────────────────────────┐
│             SwiftUI Presentation Layer                 │
│      ContentView  •  QuickControlsView  •  Theme        │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                  HeadphonesModel                       │
│    Observable ViewModel  •  Global Shortcuts  •  State │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                 HeadphonesBridge (Obj-C++)             │
│        IOBluetooth  •  Thread Boundary Marshalling      │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                    Headphones (C++)                    │
│   Sony RFCOMM Protocol Engine (Packet Framing & DSP)   │
└────────────────────────────────────────────────────────┘
```

---

## 📄 License & Credits

- Licensed under the [MIT License](LICENSE).
- Reverse-engineered Bluetooth RFCOMM protocol based on community research from [SonyHeadphonesClient](https://github.com/Plutoberth/SonyHeadphonesClient) and [SonyBridge](https://github.com/AmitRajput-Dev/SonyBridge).
- *Disclaimer: This project is an independent open-source utility and is not affiliated with, endorsed by, or associated with Sony Corporation.*
