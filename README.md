# XM6 Hub (SonyBridge)

A lightweight, native macOS menu-bar utility designed specifically for the **Sony WH-1000XM6** headphones — control Noise Cancelling, Ambient Sound, 10-band EQ profiles, and battery status directly from your Mac without needing your phone.

---

## ✨ Features

- 🍫 **Compact Menu-Bar Agent (`LSUIElement`)**: Lives quietly in your macOS menu bar with no Dock clutter. Click the icon anytime to open the sleek popover controls.
- 🎚️ **Ambient Sound & ANC Control**: Instant switching between **Noise Cancelling**, **Ambient Sound** (0–20 levels with fine slider), and **Off**.
- 🗣️ **Focus on Voice**: Quickly toggle voice passthrough mode while in Ambient Sound.
- 🎛️ **10-Band Hardware Equalizer**:
  - Full support for the WH-1000XM6 ten-band hardware EQ (`31Hz`, `63Hz`, `125Hz`, `250Hz`, `500Hz`, `1kHz`, `2kHz`, `4kHz`, `8kHz`, `16kHz`).
  - **Tuned Built-in Profiles**: *Flat*, *Bass Boost*, *Excited (V-Shape)*, *Vocal Clarity*, *Treble Boost*, and *Warm & Relaxed*.
  - **Custom Preset Manager**: Adjust any frequency and click **Save Preset** to save, name, and manage unlimited personal curves.
- ⌨️ **System-Wide Global Hotkeys**:
  - `⌃ ⌥ ⌘ A` (*Control + Option + Command + A*): Cycle **Noise Cancelling** $\rightarrow$ **Ambient Sound** $\rightarrow$ **Off** from any app.
  - `⌃ ⌥ ⌘ V` (*Control + Option + Command + V*): Toggle **Focus on Voice**.
- 🔄 **Seamless Background Auto-Connect**:
  - Smart multi-attribute detection (Sony Vendor ID `0x054C`, Product ID `0x0F8A`, and custom name parsing like `Tarun's XM6`).
  - Automatically reconnects whenever your headphones turn on and connect to macOS Bluetooth.
- 🔋 **Live Battery & Audio Codec**: Live battery readout, charging status, active Bluetooth codec (LDAC / AAC / SBC), and firmware info.
- 🎨 **Midnight Blue Theme**: Rich Dark Navy & Cobalt/Electric Sky Blue interface crafted to match the Midnight Blue XM6 colorway.
- 🖼️ **Custom Product Render**: Official transparent Midnight Blue XM6 hero artwork.

---

## ⌨️ Global Shortcuts

| Shortcut | Action | Scope |
|---|---|---|
| **`⌃ ⌥ ⌘ A`** | Cycle **Noise Cancelling** $\rightarrow$ **Ambient Sound** $\rightarrow$ **Off** | Global (System-wide) |
| **`⌃ ⌥ ⌘ V`** | Toggle **Focus on Voice** passthrough | Global (System-wide) |

*(Hotkeys are registered via macOS Carbon Events and work without requiring Accessibility/Input Monitoring permissions).*

---

## 🛠️ Building & Running on macOS

### Requirements:
- macOS 12.0 or newer
- Xcode 15+ (with Command Line Tools)

### Build with Xcode:
```bash
# Build the application
xcodebuild -project Client/macos/SonyHeadphonesClient.xcodeproj \
           -scheme SonyHeadphonesClient \
           -configuration Release \
           CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO build
```

The compiled application bundle will be placed in:
```
build/XM6 Hub.app
```
Drag `XM6 Hub.app` into your `/Applications` folder to use it permanently.

---

## 🎧 Customizing Headphone Image

To replace the headphone image with your own custom render or photo:
1. Prepare a transparent PNG image (around $400 \times 400\text{px}$).
2. Save it as `wh-1000xm6.png`.
3. Replace the file at:
   ```
   Client/macos/Assets.xcassets/wh-1000xm6.imageset/wh-1000xm6.png
   ```
4. Rebuild the app.

---

## 📜 Credits & License

* Reverse-engineered Sony Bluetooth RFCOMM protocol based on research from the open-source community ([SonyHeadphonesClient](https://github.com/Plutoberth/SonyHeadphonesClient) & [SonyBridge](https://github.com/AmitRajput-Dev/SonyBridge)).
* Released under the [MIT License](LICENSE). Not affiliated with Sony Corporation.
