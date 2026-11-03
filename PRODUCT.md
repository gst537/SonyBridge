# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Users

Mac power users who use Sony WH-1000XM6 headphones daily across desktop workflows, wanting rapid, frictionless menu-bar control over ANC, ambient sound, and 10-band hardware EQ without reaching for their phone or opening the mobile companion app.

## Product Purpose

Provide a lightweight, native macOS menu-bar companion (`LSUIElement`) that controls hardware-level Noise Cancelling, 20-level Ambient Sound with Focus on Voice, custom 10-band equalizer curves, and battery/codec telemetry directly from the Mac.

## Positioning

A dedicated, native desktop utility tailored to the Sony WH-1000XM6, communicating over native Bluetooth RFCOMM to configure the headphone DSP in real time with permission-free global hotkeys.

## Operating Context

- Operates as a persistent menu-bar popover on macOS 12+.
- Automatically discovers and connects to the WH-1000XM6 (Vendor ID `0x054C`, Product ID `0x0F8A`) in the background.
- Global system hotkeys (`⌃ ⌥ ⌘ A` for ANC cycling, `⌃ ⌥ ⌘ V` for Voice Focus) work from any active workspace without requiring Accessibility or Input Monitoring permissions.

## Capabilities and Constraints

- **Hardware EQ**: 10 frequency bands (`31Hz`, `63Hz`, `125Hz`, `250Hz`, `500Hz`, `1kHz`, `2kHz`, `4kHz`, `8kHz`, `16kHz`), built-in profiles, and local preset saving.
- **ANC / Ambient**: Noise Cancelling, Off, and Ambient Sound (0–20 slider) with Focus on Voice mode.
- **Telemetry**: Live battery level, charging status, active audio codec (LDAC / AAC / SBC), and firmware version.
- **Constraints**: Native macOS AppKit + SwiftUI architecture interfacing with C++ RFCOMM drivers via Objective-C++ bridge.

## Brand Commitments

- **Name**: Sony Hub (SonyBridge).
- **Aesthetic**: Midnight Blue Theme matching the Midnight Blue XM6 hardware—rich dark navy, electric sky blue accents, and subtle translucent frosted glass elements.
- **Assets**: Transparent official Midnight Blue XM6 hero artwork at `Client/macos/Assets.xcassets/wh-1000xm6.imageset/wh-1000xm6.png`.

## Evidence on Hand

- Native macOS application source: `Client/macos/` (`ContentView.swift`, `MenuBarController.swift`, `Theme.swift`, `HeadphonesBridge.mm`).
- C++ RFCOMM communication protocol implementation: `Client/Headphones.cpp`.
- Asset catalogs and build configurations: `Client/macos/SonyHeadphonesClient.xcodeproj`.

## Product Principles

- **Zero Friction**: Sits unobtrusively in the menu bar; never clutters the Dock and triggers instantly via global hotkeys.
- **Direct DSP Control**: Manipulate the headphone hardware directly rather than relying on system audio driver filtering.
- **Hardware-Matched Craft**: Mirror the industrial design of the WH-1000XM6 Midnight Blue edition with high-contrast type and native translucency.
- **Silent Reliability**: Seamlessly reconnect when headphones power on without user intervention or CPU drain.

## Accessibility & Inclusion

- System-wide keyboard accessibility via global hotkeys.
- Dynamic high-contrast states for active EQ modes, sliders, and toggle indicators.

