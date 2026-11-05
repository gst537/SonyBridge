import AppKit
import SwiftUI

// MARK: - Asset Loader
let hpPath = "Client/macos/Assets.xcassets/wh-1000xm6.imageset/wh-1000xm6.png"
let hpImage: NSImage = {
    if let img = NSImage(contentsOfFile: hpPath) { return img }
    let fallback = NSImage(size: NSSize(width: 200, height: 200))
    return fallback
}()

// MARK: - Theme Palettes
enum ShowcaseTheme {
    case studioGraphite
    case signatureGold
    case nativeGlass

    var background: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0x141415)
        case .signatureGold:  return Color(hex: 0x101012)
        case .nativeGlass:    return Color(hex: 0x16181e)
        }
    }

    var card: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0x19191b)
        case .signatureGold:  return Color(hex: 0x171719)
        case .nativeGlass:    return Color(hex: 0x1e212b).opacity(0.85)
        }
    }

    var raised: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0x232325)
        case .signatureGold:  return Color(hex: 0x202023)
        case .nativeGlass:    return Color(hex: 0x282c39).opacity(0.85)
        }
    }

    var cardStroke: Color {
        switch self {
        case .studioGraphite: return Color.white.opacity(0.08)
        case .signatureGold:  return Color.white.opacity(0.08)
        case .nativeGlass:    return Color.white.opacity(0.12)
        }
    }

    var primary: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0xededed)
        case .signatureGold:  return Color(hex: 0xededed)
        case .nativeGlass:    return Color(hex: 0xf5f5f7)
        }
    }

    var secondary: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0xa1a1a6)
        case .signatureGold:  return Color(hex: 0x9a9a9f)
        case .nativeGlass:    return Color(hex: 0xa0a5b5)
        }
    }

    var accent: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0x38bdf8)
        case .signatureGold:  return Color(hex: 0xd4af37)
        case .nativeGlass:    return Color(hex: 0x0a84ff)
        }
    }

    var accentText: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0x38bdf8)
        case .signatureGold:  return Color(hex: 0xe5a93c)
        case .nativeGlass:    return Color(hex: 0x64d2ff)
        }
    }

    var faderCapTop: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0x3e3e42)
        case .signatureGold:  return Color(hex: 0x38342c)
        case .nativeGlass:    return Color(hex: 0x323846)
        }
    }

    var faderCapBottom: Color {
        switch self {
        case .studioGraphite: return Color(hex: 0x18181a)
        case .signatureGold:  return Color(hex: 0x1a1815)
        case .nativeGlass:    return Color(hex: 0x161820)
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: 1.0
        )
    }
}

// MARK: - Studio Fader
struct StudioFaderVisual: View {
    let label: String
    let value: Int // 0..12, center 6
    let theme: ShowcaseTheme
    var compact: Bool = false

    var body: some View {
        let norm = Double(value) / 12.0
        let travel: CGFloat = compact ? 56 : 80
        let thumbHeight: CGFloat = compact ? 11 : 14
        let thumbWidth: CGFloat = compact ? 18 : 22
        let thumbY = (1.0 - norm) * (travel - thumbHeight)

        VStack(spacing: compact ? 3 : 5) {
            Text(label)
                .font(.system(size: compact ? 8 : 9, weight: .bold, design: .monospaced))
                .foregroundColor(theme.secondary)

            ZStack(alignment: .top) {
                // Track Slot
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color.black.opacity(0.55))
                    .frame(width: compact ? 4 : 5, height: travel)
                    .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5))

                // Center Notch (0 dB)
                Rectangle()
                    .fill(theme.secondary.opacity(0.35))
                    .frame(width: compact ? 10 : 12, height: 1)
                    .offset(y: travel / 2)

                // Illuminated Level Line
                let centerProgress = (travel - thumbHeight) / 2
                let barTop = min(centerProgress + thumbHeight / 2, thumbY + thumbHeight / 2)
                let barHeight = abs(centerProgress - thumbY)
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(theme.accent.opacity(0.85))
                    .frame(width: compact ? 2.5 : 3, height: max(barHeight, 0))
                    .offset(y: barTop)

                // Machined Cap
                ZStack {
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(LinearGradient(colors: [theme.faderCapTop, theme.faderCapBottom], startPoint: .top, endPoint: .bottom))
                        .shadow(color: Color.black.opacity(0.4), radius: 2, x: 0, y: 1)

                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)

                    Rectangle()
                        .fill(theme.accent.opacity(0.9))
                        .frame(width: compact ? 12 : 16, height: 1)
                }
                .frame(width: thumbWidth, height: thumbHeight)
                .offset(y: thumbY)
            }
            .frame(width: thumbWidth + 4, height: travel)

            // Value
            let db = value - 6
            Text(db == 0 ? "0" : (db > 0 ? "+\(db)" : "\(db)"))
                .font(.system(size: compact ? 8 : 9, weight: .semibold, design: .monospaced))
                .foregroundColor(db != 0 ? theme.primary : theme.secondary.opacity(0.6))
        }
        .frame(width: compact ? 25 : 28)
    }
}

// MARK: - Frequency Curve
struct FrequencyCurveVisual: View {
    let bands: [Int] // 0..12
    let theme: ShowcaseTheme

    var body: some View {
        let levels = bands.map { Double($0) / 12.0 }
        ZStack {
            // Grid
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                // 0dB reference dashed line
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h / 2))
                    p.addLine(to: CGPoint(x: w, y: h / 2))
                }
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                .foregroundColor(Color.white.opacity(0.08))

                ForEach([0.25, 0.5, 0.75], id: \.self) { frac in
                    Path { p in
                        p.move(to: CGPoint(x: w * frac, y: 0))
                        p.addLine(to: CGPoint(x: w * frac, y: h))
                    }
                    .stroke(Color.white.opacity(0.04), lineWidth: 1)
                }
            }

            // Curve Fill
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let inset: CGFloat = 8
                let step = (w - 2 * inset) / CGFloat(levels.count - 1)
                let pts = levels.enumerated().map { i, lev in
                    CGPoint(x: inset + CGFloat(i) * step, y: h - inset - CGFloat(lev) * (h - 2 * inset))
                }

                Path { p in
                    p.move(to: pts[0])
                    for i in 1..<pts.count {
                        let midX = (pts[i - 1].x + pts[i].x) / 2
                        p.addCurve(to: pts[i], control1: CGPoint(x: midX, y: pts[i - 1].y), control2: CGPoint(x: midX, y: pts[i].y))
                    }
                    p.addLine(to: CGPoint(x: w - inset, y: h))
                    p.addLine(to: CGPoint(x: inset, y: h))
                    p.closeSubpath()
                }
                .fill(LinearGradient(colors: [theme.accent.opacity(0.16), theme.accent.opacity(0.01)], startPoint: .top, endPoint: .bottom))

                // Stroke
                Path { p in
                    p.move(to: pts[0])
                    for i in 1..<pts.count {
                        let midX = (pts[i - 1].x + pts[i].x) / 2
                        p.addCurve(to: pts[i], control1: CGPoint(x: midX, y: pts[i - 1].y), control2: CGPoint(x: midX, y: pts[i].y))
                    }
                }
                .stroke(theme.accent, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))

                // Node dots
                ForEach(pts.indices, id: \.self) { i in
                    Circle()
                        .fill(Color.white)
                        .frame(width: 3.5, height: 3.5)
                        .position(pts[i])
                }
            }
        }
        .frame(height: 52)
        .padding(.horizontal, 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.black.opacity(0.35))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.white.opacity(0.06), lineWidth: 1))
        )
    }
}

// MARK: - Main Application Console Window
struct MainAppConsoleVisual: View {
    let theme: ShowcaseTheme
    let eqBands: [Int] = [9, 10, 8, 6, 6, 7, 8, 8, 9, 8] // Studio Mastering Curve
    let labels = ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]

    var body: some View {
        VStack(spacing: 0) {
            // macOS Window Titlebar
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Circle().fill(Color(hex: 0xff5f56)).frame(width: 10, height: 10)
                    Circle().fill(Color(hex: 0xffbd2e)).frame(width: 10, height: 10)
                    Circle().fill(Color(hex: 0x27c93f)).frame(width: 10, height: 10)
                }
                Spacer()
                Text("Sony Hub")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(theme.primary.opacity(0.85))
                Spacer()
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 11))
                    .foregroundColor(theme.secondary)
            }
            .padding(.horizontal, 14)
            .frame(height: 32)
            .background(theme.card.opacity(0.95))
            .overlay(Divider().background(theme.cardStroke), alignment: .bottom)

            // Content Columns
            HStack(alignment: .top, spacing: 18) {
                // Left Column: Product Stage & Listening Mode
                VStack(spacing: 14) {
                    // Stage
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: 0x161618))
                                .frame(width: 130, height: 130)
                            Circle()
                                .strokeBorder(theme.cardStroke, lineWidth: 1)
                                .frame(width: 130, height: 130)

                            Image(nsImage: hpImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 120, height: 120)
                        }

                        VStack(spacing: 3) {
                            Text("WH-1000XM6")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(theme.primary)
                            Text("Wireless Noise Canceling Stereo Headset")
                                .font(.system(size: 10))
                                .foregroundColor(theme.secondary)
                        }

                        // Status Chips
                        HStack(spacing: 6) {
                            HStack(spacing: 4) {
                                Circle().fill(Color(hex: 0x4cc38a)).frame(width: 5, height: 5)
                                Text("Connected")
                                    .font(.system(size: 9.5, weight: .medium))
                                    .foregroundColor(theme.secondary)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(theme.raised, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(theme.cardStroke, lineWidth: 1))

                            HStack(spacing: 4) {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 8))
                                    .foregroundColor(theme.accent)
                                Text("83%")
                                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                    .foregroundColor(theme.primary)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(theme.raised, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(theme.cardStroke, lineWidth: 1))

                            Text("LDAC 96kHz")
                                .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                .foregroundColor(theme.accentText)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(theme.raised, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(theme.cardStroke, lineWidth: 1))
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))

                    // Ambient Sound Control Card
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Ambient Sound Control")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.primary)

                        HStack(spacing: 0) {
                            ancButton("Noise Canceling", icon: "waveform.badge.minus", active: true)
                            ancButton("Ambient Sound", icon: "ear", active: false)
                            ancButton("Off", icon: "power", active: false)
                        }
                        .padding(2)
                        .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(theme.cardStroke, lineWidth: 1))
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))

                    // Listening Mode Card
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Listening Mode")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(theme.primary)
                            Spacer()
                            Text("Spatial Audio")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(theme.secondary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(theme.raised, in: RoundedRectangle(cornerRadius: 4))
                        }

                        VStack(spacing: 5) {
                            modeRow("Cinema", sub: "Immersive soundstage & enhanced sub-bass", selected: true)
                            modeRow("Concert Hall", sub: "Wide acoustic reverberation & vocal lift", selected: false)
                            modeRow("BGM Focus", sub: "Mellow treble tailored for long work sessions", selected: false)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))
                }
                .frame(width: 290)

                // Right Column: 10-Band Graphic Equalizer & Device Management
                VStack(spacing: 14) {
                    // Equalizer Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            HStack(spacing: 6) {
                                Text("Equalizer")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(theme.primary)
                                Text("10-band")
                                    .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(theme.raised, in: RoundedRectangle(cornerRadius: 4))
                                    .foregroundColor(theme.secondary)
                            }
                            Spacer()
                            Text("Studio Master")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundColor(theme.accentText)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2.5)
                                .background(theme.raised, in: RoundedRectangle(cornerRadius: 5))
                                .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(theme.cardStroke, lineWidth: 1))
                        }

                        // Spectrum Curve
                        FrequencyCurveVisual(bands: eqBands, theme: theme)

                        // Studio Console Faders
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Frequency Response")
                                    .font(.system(size: 10.5, weight: .semibold))
                                    .foregroundColor(theme.primary)
                                Spacer()
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.counterclockwise")
                                    Text("Reset Flat")
                                }
                                .font(.system(size: 9.5, weight: .medium))
                                .foregroundColor(theme.secondary)
                            }

                            HStack(spacing: 2) {
                                ForEach(0..<labels.count, id: \.self) { i in
                                    StudioFaderVisual(label: labels[i], value: eqBands[i], theme: theme)
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.black.opacity(0.35))
                                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(theme.cardStroke, lineWidth: 1))
                            )
                        }

                        // Clear Bass Tactile Slider
                        HStack(spacing: 10) {
                            HStack(spacing: 5) {
                                Image(systemName: "waveform.badge.plus")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(theme.accent)
                                Text("Clear Bass")
                                    .font(.system(size: 10.5, weight: .medium))
                                    .foregroundColor(theme.primary)
                            }
                            .frame(width: 85, alignment: .leading)

                            // Slider Bar
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.black.opacity(0.45))
                                    .frame(height: 5)
                                    .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5))

                                RoundedRectangle(cornerRadius: 3)
                                    .fill(theme.accent)
                                    .frame(width: 140, height: 5)

                                ZStack {
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(LinearGradient(colors: [theme.faderCapTop, theme.faderCapBottom], startPoint: .top, endPoint: .bottom))
                                        .frame(width: 15, height: 16)
                                        .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                                    Rectangle().fill(theme.accent).frame(width: 1, height: 8)
                                }
                                .position(x: 140, y: 8)
                            }
                            .frame(height: 16)

                            Text("+4")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(theme.accentText)
                                .frame(width: 24, alignment: .trailing)
                        }
                        .padding(.top, 2)
                    }
                    .padding(14)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))

                    // Bluetooth Multipoint Card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Audio Routing & Multipoint")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(theme.primary)
                            Spacer()
                            Text("2 Devices Paired")
                                .font(.system(size: 9.5))
                                .foregroundColor(theme.secondary)
                        }

                        HStack(spacing: 8) {
                            deviceChip("MacBook Pro 16\"", active: true, icon: "laptopcomputer")
                            deviceChip("Tarun's iPhone 16 Pro", active: false, icon: "iphone")
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))
                }
                .frame(maxWidth: .infinity)
            }
            .padding(18)
        }
        .frame(width: 760, height: 560)
        .background(theme.background)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(theme.cardStroke, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.45), radius: 24, x: 0, y: 12)
    }

    private func ancButton(_ title: String, icon: String, active: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .medium))
            Text(title)
                .font(.system(size: 11, weight: active ? .semibold : .regular))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 28)
        .background(active ? theme.raised : Color.clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(active ? Color.white.opacity(0.12) : Color.clear, lineWidth: 1))
        .foregroundColor(active ? theme.primary : theme.secondary)
    }

    private func modeRow(_ name: String, sub: String, selected: Bool) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(selected ? theme.accent : theme.secondary.opacity(0.3))
                .frame(width: 6, height: 6)

            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.system(size: 11, weight: selected ? .semibold : .regular))
                    .foregroundColor(selected ? theme.primary : theme.secondary)
                Text(sub)
                    .font(.system(size: 9.5))
                    .foregroundColor(theme.secondary.opacity(0.7))
            }
            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(selected ? theme.raised : Color.clear, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(selected ? Color.white.opacity(0.10) : Color.clear, lineWidth: 1))
    }

    private func deviceChip(_ name: String, active: Bool, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundColor(active ? theme.accent : theme.secondary)
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.system(size: 10.5, weight: active ? .semibold : .regular))
                    .foregroundColor(active ? theme.primary : theme.secondary)
                Text(active ? "Active Output" : "Standby")
                    .font(.system(size: 8.5))
                    .foregroundColor(active ? Color(hex: 0x4cc38a) : theme.secondary.opacity(0.6))
            }
            Spacer()
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(active ? theme.raised : Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(active ? Color.white.opacity(0.12) : theme.cardStroke, lineWidth: 1))
    }
}

// MARK: - Menu Bar Quick Controls Popover
struct QuickControlsPopoverVisual: View {
    let theme: ShowcaseTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(spacing: 10) {
                Image(nsImage: hpImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: 1) {
                    Text("WH-1000XM6")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(theme.primary)
                    HStack(spacing: 4) {
                        Circle().fill(Color(hex: 0x4cc38a)).frame(width: 5, height: 5)
                        Text("Connected • 83%")
                            .font(.system(size: 10.5))
                            .foregroundColor(theme.secondary)
                    }
                }
                Spacer()
                Text("LDAC")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(theme.accentText)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(theme.raised, in: RoundedRectangle(cornerRadius: 4))
            }

            Divider().background(theme.cardStroke)

            // Noise Control
            VStack(alignment: .leading, spacing: 6) {
                Text("Ambient Sound Control")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(theme.secondary)

                HStack(spacing: 0) {
                    popoverBtn("Noise Canceling", icon: "waveform.badge.minus", active: true)
                    popoverBtn("Ambient", icon: "ear", active: false)
                    popoverBtn("Off", icon: "power", active: false)
                }
                .padding(2)
                .background(Color.black.opacity(0.3), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(theme.cardStroke, lineWidth: 1))
            }

            Divider().background(theme.cardStroke)

            // Listening Mode
            HStack {
                Text("Listening Mode")
                    .font(.system(size: 11))
                    .foregroundColor(theme.secondary)
                Spacer()
                Text("Cinema (Studio Master)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(theme.primary)
            }

            // Audio Routing
            HStack {
                Text("Audio Routing")
                    .font(.system(size: 11))
                    .foregroundColor(theme.secondary)
                Spacer()
                Text("MacBook Pro 16\"")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(theme.primary)
            }

            Divider().background(theme.cardStroke)

            // Footer
            HStack {
                Text("Open Console")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(theme.accent)
                Spacer()
                Text("Quit")
                    .font(.system(size: 11))
                    .foregroundColor(theme.secondary.opacity(0.6))
            }
        }
        .padding(14)
        .frame(width: 300)
        .background(theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.4), radius: 18, x: 0, y: 8)
    }

    private func popoverBtn(_ title: String, icon: String, active: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 9.5))
            Text(title).font(.system(size: 10.5, weight: active ? .semibold : .regular))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 26)
        .background(active ? theme.raised : Color.clear, in: RoundedRectangle(cornerRadius: 5))
        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(active ? Color.white.opacity(0.12) : Color.clear, lineWidth: 1))
        .foregroundColor(active ? theme.primary : theme.secondary)
    }
}

// MARK: - Connection HUD Notch Visual
struct ConnectionHUDNotchVisual: View {
    let expanded: Bool
    let theme: ShowcaseTheme

    var body: some View {
        VStack(spacing: 0) {
            if !expanded {
                // Compact Pill
                HStack(spacing: 10) {
                    Image(nsImage: hpImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)

                    VStack(alignment: .leading, spacing: 1) {
                        Text("WH-1000XM6")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.primary)
                        HStack(spacing: 4) {
                            Circle().fill(Color(hex: 0x4cc38a)).frame(width: 4.5, height: 4.5)
                            Text("Connected")
                                .font(.system(size: 9.5))
                                .foregroundColor(theme.secondary)
                        }
                    }

                    Spacer(minLength: 12)

                    HStack(spacing: 4) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 9))
                            .foregroundColor(theme.accent)
                        Text("83%")
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundColor(theme.primary)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(theme.raised, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(theme.cardStroke, lineWidth: 1))
                }
                .padding(.horizontal, 14)
                .frame(width: 310, height: 44)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(theme.cardStroke, lineWidth: 1))
                .shadow(color: Color.black.opacity(0.4), radius: 14, x: 0, y: 6)
            } else {
                // Expanded
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        Image(nsImage: hpImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 32, height: 32)

                        VStack(alignment: .leading, spacing: 1) {
                            Text("WH-1000XM6")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(theme.primary)
                            Text("Noise Canceling Active • LDAC 96kHz")
                                .font(.system(size: 10))
                                .foregroundColor(theme.secondary)
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 9))
                                .foregroundColor(theme.accent)
                            Text("83%")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(theme.primary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3.5)
                        .background(theme.raised, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(theme.cardStroke, lineWidth: 1))
                    }

                    HStack(spacing: 6) {
                        hudBtn("Noise Canceling", icon: "waveform.badge.minus", active: true)
                        hudBtn("Ambient Sound", icon: "ear", active: false)
                        hudBtn("Off", icon: "power", active: false)
                    }
                }
                .padding(14)
                .frame(width: 380)
                .background(theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(theme.cardStroke, lineWidth: 1))
                .shadow(color: Color.black.opacity(0.45), radius: 20, x: 0, y: 8)
            }
        }
    }

    private func hudBtn(_ title: String, icon: String, active: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(title).font(.system(size: 11, weight: active ? .semibold : .regular))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 28)
        .background(active ? theme.raised : Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(active ? Color.white.opacity(0.12) : theme.cardStroke, lineWidth: 1))
        .foregroundColor(active ? theme.primary : theme.secondary)
    }
}

// MARK: - Combined Notch Showcase
struct NotchShowcaseVisual: View {
    let theme: ShowcaseTheme = .studioGraphite

    var body: some View {
        HStack(spacing: 32) {
            VStack(spacing: 10) {
                ConnectionHUDNotchVisual(expanded: false, theme: theme)
                Text("Compact connection banner on connect")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(theme.secondary)
            }

            VStack(spacing: 10) {
                ConnectionHUDNotchVisual(expanded: true, theme: theme)
                Text("Hover to expand quick controls")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(theme.secondary)
            }
        }
        .padding(32)
        .background(theme.background)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(theme.cardStroke, lineWidth: 1))
    }
}

// MARK: - Equalizer Feature Showcase
struct EqualizerFeatureVisual: View {
    let theme: ShowcaseTheme = .studioGraphite

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            // Equalizer Window
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    HStack(spacing: 6) {
                        Text("Equalizer")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.primary)
                        Text("10-band")
                            .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(theme.raised, in: RoundedRectangle(cornerRadius: 4))
                            .foregroundColor(theme.secondary)
                    }
                    Spacer()
                    Text("Studio Mastering")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(theme.accentText)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(theme.raised, in: RoundedRectangle(cornerRadius: 5))
                        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(theme.cardStroke, lineWidth: 1))
                }

                FrequencyCurveVisual(bands: [9, 10, 8, 6, 6, 7, 8, 8, 9, 8], theme: theme)

                HStack(spacing: 3) {
                    let labels = ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]
                    let bands = [9, 10, 8, 6, 6, 7, 8, 8, 9, 8]
                    ForEach(0..<labels.count, id: \.self) { i in
                        StudioFaderVisual(label: labels[i], value: bands[i], theme: theme)
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 6)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.35)).overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(theme.cardStroke, lineWidth: 1)))

                HStack(spacing: 10) {
                    HStack(spacing: 5) {
                        Image(systemName: "waveform.badge.plus").foregroundColor(theme.accent).font(.system(size: 11))
                        Text("Clear Bass").font(.system(size: 11, weight: .medium)).foregroundColor(theme.primary)
                    }
                    .frame(width: 85, alignment: .leading)

                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3).fill(Color.black.opacity(0.45)).frame(height: 5)
                        RoundedRectangle(cornerRadius: 3).fill(theme.accent).frame(width: 140, height: 5)
                        RoundedRectangle(cornerRadius: 3).fill(theme.faderCapTop).frame(width: 14, height: 16)
                            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                            .position(x: 140, y: 8)
                    }
                    .frame(height: 16)

                    Text("+4").font(.system(size: 10.5, weight: .bold, design: .monospaced)).foregroundColor(theme.accentText)
                }
            }
            .padding(18)
            .frame(width: 440)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(theme.cardStroke, lineWidth: 1))

            // Quick Controls Popover
            QuickControlsPopoverVisual(theme: theme)
        }
        .padding(28)
        .background(theme.background)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(theme.cardStroke, lineWidth: 1))
    }
}

// MARK: - Themes Comparison Triptych
struct ThemesShowcaseVisual: View {
    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            themeCard(
                name: "Studio Graphite",
                badge: "DEFAULT",
                sub: "Anodized space gray aluminum with warm studio amber telemetry",
                theme: .studioGraphite,
                eqBands: [8, 9, 7, 6, 6, 7, 8, 8, 9, 8]
            )
            themeCard(
                name: "Sony Signature",
                badge: "CHAMPAGNE",
                sub: "Machined brass accents and warm metallic needles on obsidian",
                theme: .signatureGold,
                eqBands: [9, 8, 7, 6, 7, 8, 8, 9, 9, 8]
            )
            themeCard(
                name: "Native Glass",
                badge: "VIBRANCY",
                sub: "Translucent optical vibrancy with macOS system blue highlights",
                theme: .nativeGlass,
                eqBands: [7, 8, 8, 7, 6, 7, 8, 9, 8, 9]
            )
        }
        .padding(24)
        .background(Color(hex: 0x0a0a0c))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.white.opacity(0.08), lineWidth: 1))
    }

    private func themeCard(name: String, badge: String, sub: String, theme: ShowcaseTheme, eqBands: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(name)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(theme.primary)
                    Spacer()
                    Text(badge)
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2.5)
                        .background(theme.accent.opacity(0.15), in: RoundedRectangle(cornerRadius: 4))
                        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(theme.accent.opacity(0.3), lineWidth: 0.5))
                        .foregroundColor(theme.accentText)
                }

                Text(sub)
                    .font(.system(size: 10.5))
                    .foregroundColor(theme.secondary)
                    .lineLimit(2)
                    .frame(height: 28, alignment: .topLeading)
            }

            // Mode Selector Bar
            HStack(spacing: 6) {
                modeSegment(title: "Noise Canceling", icon: "shield.fill", active: true, theme: theme)
                modeSegment(title: "Ambient", icon: "waveform", active: false, theme: theme)
                modeSegment(title: "Off", icon: "circle.slash", active: false, theme: theme)
            }

            // 10-Band EQ & Telemetry Rack
            VStack(spacing: 10) {
                HStack {
                    HStack(spacing: 4) {
                        Circle().fill(theme.accent).frame(width: 5, height: 5)
                        Text("10-Band EQ")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(theme.accentText)
                    }
                    Spacer()
                    Text("LDAC 96kHz")
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundColor(theme.secondary)
                }

                // Calibrated Curve Visual
                FrequencyCurveVisual(bands: eqBands, theme: theme)
                    .frame(height: 38)

                // Precision Faders Rack
                HStack(spacing: 3) {
                    let labels = ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]
                    ForEach(0..<labels.count, id: \.self) { i in
                        StudioFaderVisual(label: labels[i], value: eqBands[i], theme: theme, compact: true)
                    }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 4)
                .background(Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 6))
            }
            .padding(12)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(theme.cardStroke, lineWidth: 1))

            // Bottom Acoustic Telemetry Bar
            HStack {
                HStack(spacing: 5) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 9))
                        .foregroundColor(theme.accent)
                    Text("83%")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(theme.primary)
                }

                Spacer()

                HStack(spacing: 4) {
                    Circle().fill(Color(hex: 0x4cc38a)).frame(width: 4, height: 4)
                    Text("ANC Active")
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundColor(theme.secondary)
                }

                Spacer()

                Text("WH-1000XM6")
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(theme.primary.opacity(0.85))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(theme.raised, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(theme.cardStroke, lineWidth: 0.5))
        }
        .padding(16)
        .frame(width: 356)
        .background(theme.background, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))
    }

    private func modeSegment(title: String, icon: String, active: Bool, theme: ShowcaseTheme) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .semibold))
            Text(title)
                .font(.system(size: 9.5, weight: active ? .semibold : .regular))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 24)
        .background(active ? theme.raised : Color.clear, in: RoundedRectangle(cornerRadius: 5))
        .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(active ? Color.white.opacity(0.12) : Color.clear, lineWidth: 0.8))
        .foregroundColor(active ? theme.primary : theme.secondary)
    }
}

// MARK: - 1280x640 OpenGraph Social Preview
struct SocialPreviewVisual: View {
    let theme: ShowcaseTheme = .studioGraphite

    var body: some View {
        ZStack {
            theme.background

            HStack(spacing: 48) {
                // Left: Value Proposition & Compact HUD
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sony Hub")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(theme.primary)
                        Text("Studio audio craft and native macOS companion for Sony headphones.")
                            .font(.system(size: 17, weight: .regular))
                            .foregroundColor(theme.secondary)
                            .lineSpacing(4)
                    }

                    // Authentic Notch Banner
                    ConnectionHUDNotchVisual(expanded: false, theme: theme)

                    // Feature highlights
                    VStack(alignment: .leading, spacing: 6) {
                        featureBullet("10-band hardware DSP tuning & Clear Bass")
                        featureBullet("AirPods-style MacBook notch connection HUD")
                        featureBullet("Instant listening mode & multipoint audio routing")
                    }

                    Text("Open Source • Native SwiftUI • macOS 12+")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(theme.secondary.opacity(0.7))
                }
                .frame(maxWidth: 580)

                Spacer()

                // Right: Headphone Product Asset
                ZStack {
                    Circle()
                        .fill(Color(hex: 0x161618))
                        .frame(width: 380, height: 380)
                    Circle()
                        .strokeBorder(theme.cardStroke, lineWidth: 1)
                        .frame(width: 380, height: 380)

                    Image(nsImage: hpImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 360, height: 360)
                        .shadow(color: Color.black.opacity(0.4), radius: 24, x: 0, y: 12)
                }
            }
            .padding(64)
        }
        .frame(width: 1280, height: 640)
    }

    private func featureBullet(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(theme.accent)
                .font(.system(size: 12))
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(theme.primary)
        }
    }
}

// MARK: - Main Execution Runner
@main
struct StudioVisualsRenderer {
    @MainActor
    static func main() {
        print("🎨 Rendering authentic Japanese Studio Audio Equipment visual assets...")

        // 1. Full Main Console in all 3 styles
        save(MainAppConsoleVisual(theme: .studioGraphite), to: "docs/hero-studio-graphite.png", scale: 2.0)
        save(MainAppConsoleVisual(theme: .signatureGold), to: "docs/hero-signature-gold.png", scale: 2.0)
        save(MainAppConsoleVisual(theme: .nativeGlass), to: "docs/hero-native-glass.png", scale: 2.0)

        // 2. Feature Showcases
        save(EqualizerFeatureVisual(), to: "docs/feature-10band-eq.png", scale: 2.0)
        save(NotchShowcaseVisual(), to: "docs/feature-hud-notch.png", scale: 2.0)
        save(QuickControlsPopoverVisual(theme: .studioGraphite), to: "docs/feature-quick-controls.png", scale: 2.0)
        save(ThemesShowcaseVisual(), to: "docs/themes-showcase.png", scale: 2.0)

        // 3. Social OpenGraph Card
        save(SocialPreviewVisual(), to: "docs/social-preview.png", scale: 1.0)

        // 4. Frames for Authentic Demo Animation
        // Sequence:
        // Frame 0-1: Compact HUD on connect
        save(ConnectionHUDNotchVisual(expanded: false, theme: .studioGraphite), to: "/tmp/frame_0.png", scale: 2.0)
        // Frame 2-3: Hover expanded HUD
        save(ConnectionHUDNotchVisual(expanded: true, theme: .studioGraphite), to: "/tmp/frame_1.png", scale: 2.0)
        // Frame 4-5: Quick Controls Popover
        save(QuickControlsPopoverVisual(theme: .studioGraphite), to: "/tmp/frame_2.png", scale: 2.0)
        // Frame 6-7: Studio Graphite Main Console
        save(MainAppConsoleVisual(theme: .studioGraphite), to: "/tmp/frame_3.png", scale: 2.0)
        // Frame 8-9: Sony Signature Gold Main Console
        save(MainAppConsoleVisual(theme: .signatureGold), to: "/tmp/frame_4.png", scale: 2.0)

        print("✨ All native visual assets successfully rendered!")
    }

    @MainActor
    static func save<V: View>(_ view: V, to path: String, scale: CGFloat = 2.0) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let cgImage = renderer.cgImage else {
            print("❌ Failed rendering \(path)")
            return
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        guard let data = rep.representation(using: .png, properties: [:]) else { return }
        try? data.write(to: URL(fileURLWithPath: path))
        print("✅ Saved \(path) (\(data.count) bytes)")
    }
}
