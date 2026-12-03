# Show HN Submission Draft

### Title:
`Show HN: SonyBridge – Native macOS controller for Sony WH/WF/LinkBuds headphones`

### URL:
`https://github.com/gst537/SonyBridge`

### First Comment:
```markdown
Hi HN, I built SonyBridge, an open-source native macOS controller (SwiftUI + Objective-C++ + C++) for Sony wireless headphones and earbuds (WH-1000XM2–XM6, CH/ULT/XB series, WF-1000XM4–XM6, and LinkBuds).

### Why
Sony Sound Connect only ships on iOS and Android. On macOS, switching noise canceling modes, tweaking hardware EQ curves, toggling Sony V2 Listening Modes (Background Music / Cinema), or managing multipoint playback meant unlocking a phone.

### Technical highlights
- Direct `IOBluetoothRFCOMMChannel` client over Classic Bluetooth in C++ (`Client/Headphones.cpp`) wrapped by an Objective-C++ serial command queue (`HeadphonesBridge.mm`) with automatic channel teardown/reconnect on socket drop.
- Reads firmware capability flags at handshake to support 10-band (`31 Hz`–`16 kHz`) and 5-band onboard DSP equalizers + Clear Bass, Sony V2 Listening Modes (`0xE6`/`0xE7`/`0xE8` for Background Music room sizes and Cinema 360 Upmix with automatic EQ locking), dual-battery + case telemetry, DSEE, Adaptive Volume, and multipoint playback switching/pinning.
- Uses a borderless non-activating `NSPanel` (`canJoinAllSpaces` + `fullScreenAuxiliary`, `level = .popUpMenu`) for Menu Bar Quick Controls and the top-center Connection Notch HUD so controls stay interactive above macOS Full Screen apps without triggering a Space transition.
- Includes transparent stock colorway finishes across 24 Sony models (81 variants), global Carbon hotkeys (`⌃⌥⌘A` / `⌃⌥⌘V`), and a Speak-to-Chat "Keep off on connect" option so macOS dictation does not trigger accidental playback pauses.

### Try it / Build from source
One command install (or download the Universal macOS `.zip` from Releases):
```bash
curl -fsSL https://raw.githubusercontent.com/gst537/SonyBridge/main/install.sh | bash
```
Offline C++ protocol, golden conformance, metamorphic, and receive-buffer tests run without hardware via:
```bash
bash Client/tests/run-macos.sh
```

Feedback, protocol captures for untested models, and PRs are welcome.
```
