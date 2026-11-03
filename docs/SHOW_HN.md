# Show HN Submission Draft

### Title:
`Show HN: Sony Hub – AirPods-style controls and Dynamic Island HUD for Sony headphones on macOS`

### URL:
`https://github.com/gst537/SonyBridge`

### Text / First Comment:
```markdown
Hi HN! I built Sony Hub, an open-source native macOS utility that brings the seamless "AirPods experience" to Sony WH-1000XM6, XM5, XM4, and LinkBuds headphones.

### The Problem
Sony's active noise-canceling headphones have top-tier audio hardware, but the desktop experience on macOS has always felt second-class compared to AirPods:
1. There's no fast way to adjust hardware ANC / Ambient Sound levels without reaching for your phone.
2. The 10-band hardware DSP equalizer and Listening Mode stages (Cinema, BGM Focus, Voice) are locked behind the iOS/Android app.
3. Sony headphones only accept a single concurrent Bluetooth RFCOMM socket. If a Mac utility holds the connection, opening the official Sony Sound Connect app on your phone fails with "Unable to connect".

### What Sony Hub Does
- 🏝️ **AirPods-Style Dynamic Notch HUD**: Drops smoothly from the MacBook notch / screen edge when your headphones connect, showing real-time battery, model, and active acoustic preset. Expands on hover for 1-tap ANC toggling.
- 🎛️ **Studio 10-Band Hardware DSP EQ**: Directly modulates the hardware DSP bands (`31Hz` to `16kHz`) on WH-1000XM6, with 5-band + Clear Bass fallback for XM5/XM4.
- 🎧 **Listening Modes**: 5 tuned acoustic curves (Standard, Cinema, BGM Focus, Concert Hall, Voice & Speech).
- ⌨️ **Instant Shortcuts**: `⌥ + Left Click` on the menu bar icon instantly cycles ANC → Ambient → Off. Global hotkeys (`⌃ ⌥ ⌘ A`) work system-wide without needing Accessibility permissions.
- 🤝 **Polite Mobile Coexistence**: Detects when you open Sony Sound Connect on your phone and automatically yields the Bluetooth RFCOMM channel so you never get connection collisions.

### How to Try It
One command install:
```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```
Or grab the pre-built zip from the GitHub Releases tab.

Written in Swift/SwiftUI with an Objective-C++ bridge wrapping macOS `IOBluetooth` and a C++ protocol engine. No background electron bloat, no telemetry, and minimal battery impact.

Would love feedback, bug reports, and PRs from fellow Sony headphone users on Mac!
```

