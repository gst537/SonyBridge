<div align="center">

<img src="docs/hero-studio-graphite.png" alt="Sony Hub main window running in Midnight Blue theme" width="840" />

<h1>Sony Hub for macOS</h1>

<p>
  Native SwiftUI menu bar and desktop controller for Sony wireless headphones and earbuds.<br />
  Speaks Sony's Bluetooth RFCOMM protocol directly in C++ and Objective-C++ — no Electron, no Android VM, no phone required.
</p>

<p>
  <a href="#install">Install</a> &nbsp;&middot;&nbsp;
  <a href="#features">Features</a> &nbsp;&middot;&nbsp;
  <a href="#supported-models">Supported Models</a> &nbsp;&middot;&nbsp;
  <a href="#keyboard-shortcuts">Shortcuts</a> &nbsp;&middot;&nbsp;
  <a href="#build--test">Build &amp; Test</a>
</p>

</div>

---

<p align="center">
  <img src="docs/demo.gif" alt="Sony Hub walkthrough across the Connection HUD, Menu Bar Quick Controls, and Main Console" width="760" />
</p>

Sony Hub brings Sony Sound Connect hardware controls natively to macOS 12+ with zero background bloat. Connect over standard macOS Bluetooth, switch noise canceling modes with a global shortcut, dial in a hardware 10-band or 5-band EQ curve, toggle Sony V2 Listening Modes (`Background Music` and `Cinema`), or switch active multipoint playback devices straight from your menu bar.

---

## Install

### One-command install

Installs the latest release to `/Applications/Sony Hub.app` (or compiles locally from source if Xcode Command Line Tools are available):

```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```

### Build from source

```bash
git clone https://github.com/gst537/SonyBridge.git
cd SonyBridge
./install.sh
```

> **Requirements:** macOS 12.0 (Monterey) or later, Apple Silicon or Intel Mac. Building from source requires Xcode (14+). Ensure your Sony headphones or earbuds are paired in macOS System Settings > Bluetooth before opening the app.

---

## Features

### Connection Notch HUD

<p align="center">
  <img src="docs/feature-hud-notch.png" alt="Compact and expanded Connection Notch HUD states" width="720" />
</p>

- **Top-center pill banner** docks cleanly beneath the MacBook notch or top screen edge whenever headphones connect (`ConnectionHUDController`).
- **Hover expansion** reveals **Noise Canceling**, **Ambient**, and **Off** quick toggles, battery status, active **Listening Mode** (or Bluetooth codec), a dismiss button, and a direct **Open Sony Hub** action.
- **Auto-dismissal** after 4.5 seconds (or 2.2 seconds after leaving hover), with an on/off toggle and **Preview Banner** button in Settings.

### Menu Bar Quick Controls

<p align="center">
  <img src="docs/feature-quick-controls.png" alt="Menu Bar Quick Controls panel" width="360" />
</p>

- **Single-click floating panel** works over standard Desktop spaces **and macOS Full Screen apps** without kicking you out of Full Screen, exposing Ambient Sound Control, Listening Mode (`Room` selector when Background Music is active), Equalizer preset picker, battery, codec badge, and active playback routing.
- **Dynamic menu bar icon** reflects the active playback device (`Mac`, `iPhone`, or headset) so you know which multipoint host owns audio before hitting play.
- **Option-click (`⌥` + Left Click)** on the menu bar icon cycles **Noise Canceling &rarr; Ambient &rarr; Off** immediately; **Right-click** opens quick pin/connect/quit actions.

### Hardware 10-Band &amp; 5-Band Equalizer

<p align="center">
  <img src="docs/feature-10band-eq.png" alt="10-band graphic equalizer curve, Clear Bass slider, and Quick Controls" width="780" />
</p>

- **Direct onboard DSP tuning:** curves write straight into headphone flash/DSP via Sony's Bluetooth protocol, so EQ persists even when switching to your phone.
- **10-band (`31 Hz`–`16 kHz`)** and **5-band (`400 Hz`–`16 kHz`)** vertical faders plus a dedicated **Clear Bass** (`-10` to `+10`) control, adapting automatically to the connected model's capability handshake.
- **Live smooth spline preview**, **10 built-in profiles** (`Flat`, `Cinema`, `BGM Focus`, `Concert Hall`, `Voice & Speech`, `Bass Boost`, `Excited`, `Vocal`, `Treble`, `Warm`), **Reset Flat**, and **custom saved user profiles**.

### Hardware Listening Modes (Sony V2)

- Reads firmware-advertised listening mode capabilities over Sony V2 (`0xE6` / `0xE7` / `0xE8`) on supported hardware:
  - **Standard** — direct playback with full 10-band EQ enabled.
  - **Background Music** — ambient room spatialization with **My Room**, **Living Room**, and **Cafe** room-size presets.
  - **Cinema** — 360 Spatial Sound Upmix for film and video.
- Automatically locks and dims the EQ controls while **Background Music** or **Cinema** is active to mirror Sony's DSP constraints, with state rollback if a write is rejected.

### Multipoint &amp; Audio Routing

- **Playback switching &amp; pinning** on Sony multipoint headphones lets you move or lock active audio routing (`Switch playback device`, `Switch playback device and fix`, `Fix` / `Unfix`) between your Mac, iPhone, or other connected hosts from the Devices card or menu bar.
- **Connected &amp; paired device list** displays active playback indicators, lock state, device class icons, and one-click multipoint diagnostics export.
- Hardware capability checks automatically hide multipoint controls on single-point models (such as original LinkBuds).

### Official Colorway Finishes

- Includes transparent stock colorway assets across **24 Sony models (81 official variants)** — covering WH-1000XM6/XM5/XM4/XM3/XM2, WH-CH730N/720N/530/520, WH-ULT900N, WH-XB910N/900N, MDR-XB950BT, WF-1000XM6/XM5/XM4, WF-C710N/C700N, and the LinkBuds lineup.
- Pick your exact hardware finish right below the product image in the console (for example, WH-1000XM6 in *Black*, *Platinum Silver*, *Midnight Blue*, *Smoky Pink*, *Sand Pink*, or *Deep Green*).

### Smart Hardware Controls &amp; Telemetry

- **Dual-battery &amp; case telemetry:** displays Left bud, Right bud, and Charging Case percentages with individual charging indicators on true-wireless earbuds, alongside single-pack level and charging state on over-ear headphones.
- **Active codec &amp; firmware readout:** reports `LDAC`, `AAC`, `SBC`, or `LC3` and device firmware version.
- **DSEE** toggle (DSEE Extreme / DSEE HX / DSEE depending on hardware).
- **Speak-to-Chat** with a **Keep off on connect** safeguard enabled by default so macOS dictation (`Fn` / microphone activation) never triggers accidental playback pauses after reconnecting.
- **Adaptive Volume**, **Auto Power-Off** timer (`Off`, `5 min`, `30 min`, `1 hour`, `3 hours`, `When taken off`), **Launch at Login**, **Connection Banner** toggle, and **Low-Power App Nap**.
- **Self-healing RFCOMM channel:** detects dropped Classic Bluetooth RFCOMM sockets and tears down/reconnects cleanly with protocol re-probing.

### Three Native Themes

<p align="center">
  <img src="docs/themes-showcase.png" alt="Midnight Blue, Sony Signature, and Native Glass themes side by side" width="840" />
</p>

| Theme | Aesthetic | Highlights |
| --- | --- | --- |
| **Midnight Blue** *(Default)* | Matte `#141415` obsidian surfaces | Crisp `#38BDF8` sky-blue hardware telemetry and subtle 1px borders |
| **Sony Signature** | Deep `#101012` anodized chassis | Warm champagne gold (`#D4AF37`) accents, pill buttons, and metallic bar EQ |
| **Native Glass** | Translucent `NSVisualEffectView` | Adapts to macOS Light and Dark Mode with system accent vibrancy |

---

## Supported Models

Device capabilities (10-band vs. 5-band EQ, V2 Listening Modes, 20-step Ambient Sound, Multipoint, DSEE) are discovered dynamically from headphone firmware at connection time.

| Lineup | Supported Models &amp; Stock Finishes |
| --- | --- |
| **Flagship Over-Ear** | `WH-1000XM6` (6), `WH-1000XM5` (4), `WH-1000XM4` (3), `WH-1000XM4C` (3), `WH-1000XM3` (2), `WH-1000XM2` (2) |
| **Mainstream &amp; Bass Over-Ear** | `WH-CH730N` (5), `WH-CH720N` (4), `WH-CH530` (6), `WH-CH520` (6), `ULT WEAR / WH-ULT900N` (3), `WH-XB910N` (2), `WH-XB900N` (2), `MDR-XB950BT` (2) |
| **True Wireless Earbuds** | `WF-1000XM6` (2), `WF-1000XM5` (3), `WF-1000XM4` (2), `WF-C710N` (4), `WF-C700N` (4) |
| **LinkBuds Series** | `LinkBuds` (2), `LinkBuds S` (4), `LinkBuds Open` (2), `LinkBuds Fit` (4), `LinkBuds Clip` (4) |

*Note: Sony's audio protocol is designed for Classic Bluetooth (`IOBluetoothRFCOMMChannel`) on macOS. Older V1 models (`WH-1000XM2`/`XM3`) expose 5-band EQ and Ambient Sound without V2 multipoint or hardware Listening Modes.*

---

## Keyboard Shortcuts

Global Carbon hotkeys work anywhere in macOS while Sony Hub is running:

| Shortcut | Action |
| --- | --- |
| `⌃` `⌥` `⌘` `A` | Cycle Ambient Sound Control (`Noise Canceling` &rarr; `Ambient Sound` &rarr; `Off`) |
| `⌃` `⌥` `⌘` `V` | Toggle **Voice Focus** while in Ambient Sound mode |
| `⌥` + Click menu bar icon | Cycle Ambient Sound Control directly from the menu bar |

---

## Architecture

Sony Hub isolates raw Bluetooth packet framing in portable C++, bridges safely to macOS Bluetooth in Objective-C++, and drives all UI surfaces from one reactive SwiftUI store:

```mermaid
flowchart TB
    subgraph UI["macOS UI & Global Surfaces (SwiftUI + AppKit)"]
        CW["ContentView<br/>Main Console"]
        QC["QuickControlsPanel<br/>Menu Bar Popover (Full Screen Safe)"]
        HUD["ConnectionHUDController<br/>Notch Banner NSPanel"]
        HK["GlobalHotkeyManager<br/>Carbon Hotkeys"]
    end

    subgraph State["Reactive State & Serial Bridge"]
        HM["HeadphonesModel<br/>ObservableObject + Debounce"]
        HB["HeadphonesBridge.mm<br/>Serial Command Queue & Reconnect"]
        BT["MacOSBluetoothConnector.mm<br/>IOBluetoothRFCOMMChannel Framing"]
    end

    subgraph Core["Portable C++ Sony Protocol Engine"]
        HP["Headphones.cpp + Constants.h<br/>V1/V2 Codec, EQ, Listening Mode (0xE6/0xE7/0xE8), Multipoint"]
    end

    HW(["Sony Headphones / Earbuds<br/>Classic Bluetooth RFCOMM"])

    CW & QC & HUD & HK --> HM
    HM <--> HB
    HB <--> BT
    HB <--> HP
    BT <--> HW
```

```mermaid
sequenceDiagram
    participant UI as SwiftUI View / Hotkey
    participant Model as HeadphonesModel
    participant Bridge as HeadphonesBridge (.mm)
    participant Core as Headphones (.cpp)
    participant BT as Sony Headset (RFCOMM)

    UI->>Model: Change ANC / EQ / Listening Mode
    Model->>Bridge: Enqueue command on serial queue
    Bridge->>Core: Encode Sony V1/V2 frame
    Core->>BT: Send RFCOMM packet (escaped + checksum)
    alt ACK received
        BT-->>Core: Return/Notify state frame
        Core-->>Bridge: Update capability & state fields
        Bridge-->>Model: Publish synced state on main thread
    else Channel dropped / error
        Bridge->>BT: Tear down & reopen RFCOMM + re-probe capabilities
        Bridge-->>Model: Roll back UI if rejected or disconnected
    end
```

---

## Build &amp; Test

### Run offline protocol &amp; connector tests

The C++ protocol engine, V1/V2 frame parser, golden conformance vectors, metamorphic checks, Listening Mode (`0xE6`/`0xE7`/`0xE8`) codecs, and macOS RFCOMM receive-buffer framing can be verified offline without physical headphones:

```bash
bash Client/tests/run-macos.sh
```

### Build with Xcode

Open `Client/macos/SonyHeadphonesClient.xcodeproj` in Xcode, or build a Release archive directly:

```bash
xcodebuild -project Client/macos/SonyHeadphonesClient.xcodeproj \
           -scheme SonyHeadphonesClient \
           -configuration Release \
           build
```

---

## License &amp; Acknowledgements

Released under the [MIT License](LICENSE).

- Core C++ Sony RFCOMM protocol implementation derived from [SonyHeadphonesClient](https://github.com/Plutoberth/SonyHeadphonesClient) by Nir Harel, Mor Gal, Sem Visscher, `jimzrt`, `guilhermealbm`, and contributors.
- Sony, WH-1000XM6, WF-1000XM6, LinkBuds, Clear Bass, DSEE, and 360 Spatial Sound are trademarks of Sony Corporation. This project is an independent open-source utility and is not affiliated with Sony.
