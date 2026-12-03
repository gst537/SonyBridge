---
name: SonyBridge
description: Precision native macOS audio companion for Sony headphones (WH-1000XM6, XM5, XM4, LinkBuds) featuring Midnight Blue, Native Glass, and Sony Signature aesthetics.
colors:
  primary: "#38bdf8"
  primary-deep: "#2563eb"
  neutral-bg: "#090d16"
  card-bg: "#111827"
  card-stroke: "#1e293b"
  text-primary: "#f1f5f9"
  text-secondary: "#94a3b8"
  accent-text: "#60a5fa"
  amber-accent: "#ffa032"
  amber-text: "#ffb456"
typography:
  display:
    fontFamily: "SF Pro, -apple-system, system-ui"
    fontSize: "24px"
    fontWeight: 700
  title:
    fontFamily: "SF Pro, -apple-system, system-ui"
    fontSize: "15px"
    fontWeight: 700
  body:
    fontFamily: "SF Pro, -apple-system, system-ui"
    fontSize: "13px"
    fontWeight: 400
  caption:
    fontFamily: "SF Pro, -apple-system, system-ui"
    fontSize: "11px"
    fontWeight: 500
rounded:
  sm: "4px"
  md: "8px"
  card-compact: "12px"
  card-standard: "16px"
  full: "9999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "18px"
---

## Overview

SonyBridge is an unobtrusive, high-craft macOS menu-bar utility designed for Sony headphones. The visual architecture matches physical audio equipment with Apple Human Interface Guidelines: tactile controls, clean visual feedback, dark studio contrast, and responsive feedback without visual clutter.

The app supports three distinct themes:
1. **Midnight Blue (`.refinedDark`)**: The default theme, tailored to the Midnight Blue WH-1000XM6 finish with deep navy gradients, cobalt active states, and electric sky blue accents.
2. **Native Glass (`.nativeGlass`)**: Dynamic macOS vibrancy using Apple system materials (`.regularMaterial` and `.thinMaterial`) that automatically adapt to system Light/Dark appearance.
3. **Sony Signature (`.sonySignature`)**: Audiophile reference styling with deep OLED pitch black, Walkman amber accents, capsule pills, and radar ring frequency backdrops.

## Colors

- **Primary Accent (`#38bdf8` - Electric Blue)**: Used for active slider handles, highlighted status indicators, and selected curve strokes in Midnight Blue.
- **Deep Accent (`#2563eb` - Cobalt Blue)**: Background fill for active segmented buttons and modal confirmation actions.
- **Surface & Backgrounds**:
  - App Canvas: `#090d16` (Midnight Navy).
  - Card Fill: Linear gradient from `#111827` to `#0c121e`.
  - Raised Chips: `#162032` for inactive capsules and buttons.
  - Track / Recessed: `#000000` with 40% opacity.
- **Borders & Dividers (`#1e293b`)**: 1pt hairline strokes enclosing cards, segmented controls, and dividers.
- **Typography**:
  - Primary Text: `#f1f5f9` (Crisp off-white, high contrast).
  - Secondary Text: `#94a3b8` (Muted slate for labels, frequency values, and battery percentages).
- **Signature Amber (`#ffa032` / `#ffb456`)**: Reserved exclusively for the Sony Signature theme.

## Typography

All text uses Apple system fonts (`SF Pro` and `SF Mono`) adhering to native macOS sizing standards:
- **Device Heading / Display**: 15pt–17pt Bold (`.bold`). High legibility in both menu popovers and the main window.
- **Section Headers & Metric Labels**: 11pt–12pt Semibold (`.semibold`), frequently uppercase tracked in Signature mode.
- **Body & Mode Labels**: 13pt Medium (`.medium`).
- **Telemetry & EQ Frequencies**: 10pt–11pt Monospaced numbers (`SF Mono`) for alignment of live decibel levels (`dB`), battery percentages, and frequencies.

## Layout

- **Menu Bar Popover (`QuickControlsView`)**: Fixed 320pt width, dynamic vertical height. Padded 14pt throughout, 14pt vertical stack spacing, and 12pt card internal padding.
- **Main App Window (`ContentView`)**: Minimum width 360pt, default 420pt. Padded 18pt with 16pt card corners.
- **Card Rhythm**: Content is strictly grouped into semantic cards:
  1. *Hardware Status & Telemetry* (Product render, battery, codec badge).
  2. *Noise Control Modes* (3-segment segmented control: ANC / Ambient / Off).
  3. *Equalizer & Preset Curves* (Interactive 10-band slider array and quick profile picker).

## Elevation & Depth

- **Tonal Layering**: Avoids heavy drop shadows. Depth is achieved via precise 1pt stroke borders (`#1e293b`), subtle gradient card fills, and recessed tracks (`Color.black.opacity(0.4)`).
- **Product Glow (`HeroBackdrop`)**: Soft radial gradient glow behind the headphone render (`#38bdf8` at 35% opacity in Midnight Blue; concentric amber rings in Sony Signature).
- **Glassmorphism Materials**: On `.nativeGlass`, cards use native AppKit materials (`.regularMaterial`) with dynamic background translucency.

## Shapes

- **Standard Cards**: `RoundedRectangle(cornerRadius: 16, style: .continuous)`.
- **Compact Popover Cards**: `RoundedRectangle(cornerRadius: 12, style: .continuous)`.
- **Control Segments & Buttons**: `RoundedRectangle(cornerRadius: 8, style: .continuous)`.
- **Pills & Status Chips**: Continuous `Capsule()`.

## Components

- **10-Band Studio Fader Console (`StudioFader`)**: Tactile vertical fader channels modeled after physical DAW/mixing console hardware. Features an etched vertical slot, 0 dB / center reference detent notch, bi-directional illuminated level strip, knurled fader cap with specular hairline highlight, and live monospaced decibel/step readout. Supports click-to-seek, drag gesture, and double-click to reset.
- **Calibrated Studio Slider (`StudioSlider`)**: Recessed horizontal hardware slider with 20 discrete calibration step tick marks, illuminated active track fill, and tactile draggable thumb cap.
- **Spectrum Analyzer Display (`EQPreview`)**: Real-time frequency curve with calibrated reference grid (0 dB centerline, octave guidelines), ethereal gradient area fill, and active frequency node dots (or illuminated LED VU bars in Sony Signature mode).
- **Segmented Mode Switcher (`AmbientModeControl`)**: 3-option mode selector (Noise Canceling, Ambient Sound, Off) with SF Symbol iconography, spring-physics sliding highlight pill, and 1pt hairline stroke.
- **Acoustic Stage Hero (`HeroBackdrop` + `ProductImage`)**: Concentric acoustic echo waves with atmospheric radial spotlight lighting, bold brand typography (`SONY`, `WH-1000XM6`), and high-resolution telemetry chips (Hi-Res Audio LDAC badge, battery percentage gauge).
- **SwitchRow**: Left-aligned semantic title and icon, trailing native macOS switch (`SwitchToggleStyle(tint: accent)`).
- **CapsuleButton**: Compact 12pt semibold action pill with 12pt horizontal and 5pt vertical padding.

## Do's and Don'ts

### Do:
- Use continuous curve rounded corners (`style: .continuous`) for all rounded rectangles.
- Maintain strict click/tap zones for interactive sliders and buttons with double-click reset capability.
- Keep the menu popover fixed at 320pt width to avoid layout jumping when toggling modes.
- Preserve SF Symbols with appropriate point size and weight scales.

### Don'ts:
- Do not use arbitrary drop shadows or blurry black shadows; use 1pt directional stroke borders and subtle depth.
- Do not mix web-style hamburger menus or custom title bars; respect native macOS AppKit window conventions.
- Do not hardcode raw hex values outside of `Theme.swift`.
- Do not clutter the menu bar popover with secondary settings (leave advanced configuration for the full window).

