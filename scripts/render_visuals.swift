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

// MARK: - Main Application Console Window (Matches real ContentView.swift)
struct MainAppConsoleVisual: View {
    let theme: ShowcaseTheme
    let eqBands: [Int] = [8, 9, 7, 5, 5, 6, 7, 7, 8, 7]
    let labels = ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]
    let presets = [
        "Off", "Custom", "Flat",
        "Cinema", "BGM Focus", "Concert Hall",
        "Voice & Speech", "Bass Boost", "Excited",
        "Vocal", "Treble", "Warm"
    ]
    let swatches: [UInt32] = [0x1C1D20, 0xD7D9DE, 0x22324B, 0xC8B0B2, 0xD9C5B9, 0x2F3E34]

    private var isSignature: Bool { theme == .signatureGold }

    var body: some View {
        VStack(spacing: 0) {
            // Transparent macOS Titlebar with traffic lights only (matches ViewController.mm)
            HStack(spacing: 7) {
                Circle().fill(Color(hex: 0xff5f56)).frame(width: 10, height: 10)
                Circle().fill(Color(hex: 0xffbd2e)).frame(width: 10, height: 10)
                Circle().fill(Color(hex: 0x27c93f)).frame(width: 10, height: 10)
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 28)

            // Two-column layout matching ContentView.connectedView
            HStack(alignment: .top, spacing: 18) {
                // Left Column: Hero Stage, Ambient Card, Listening Mode Card
                VStack(spacing: 14) {
                    // Bare Device Hero (matches ContentView.deviceHero)
                    VStack(spacing: 9) {
                        HStack(spacing: 8) {
                            Spacer()
                            roundIcon("ellipsis")
                            roundIcon("power")
                        }

                        ZStack {
                            Circle()
                                .fill(Color(hex: 0x161618))
                                .frame(width: 158, height: 158)
                            Circle()
                                .strokeBorder(theme.cardStroke, lineWidth: 1)
                                .frame(width: 158, height: 158)
                            Circle()
                                .strokeBorder(Color.white.opacity(0.04), lineWidth: 1)
                                .frame(width: 128, height: 128)

                            Image(nsImage: hpImage)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 144, height: 144)
                        }

                        VStack(spacing: 3) {
                            Text("WH-1000XM6")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(theme.primary)
                            Text("Wireless Noise Canceling Stereo Headset")
                                .font(.system(size: 10))
                                .foregroundColor(theme.secondary)
                        }

                        // Real StatusChips capsules
                        HStack(spacing: 6) {
                            statusPill {
                                HStack(spacing: 4) {
                                    Image(systemName: "bolt.fill")
                                        .font(.system(size: 8.5, weight: .semibold))
                                        .foregroundColor(theme.accent)
                                    Text("83%")
                                        .font(.system(size: 9.5, weight: .semibold))
                                        .foregroundColor(theme.primary)
                                }
                            }
                            statusPill {
                                Text(isSignature ? "LDAC" : "LDAC")
                                    .font(.system(size: 9.5, weight: .semibold))
                                    .foregroundColor(theme.primary)
                            }
                            statusPill {
                                HStack(spacing: 4) {
                                    Image(systemName: "waveform.badge.minus")
                                        .font(.system(size: 8.5, weight: .semibold))
                                        .foregroundColor(theme.accent)
                                    Text(isSignature ? "NOISE CANCELING" : "Noise Canceling")
                                        .font(.system(size: 9.5, weight: .semibold))
                                        .foregroundColor(theme.primary)
                                }
                            }
                        }

                        // 6 Official Colorway Swatch Dots
                        HStack(spacing: 7) {
                            ForEach(0..<swatches.count, id: \.self) { i in
                                let selected = i == 2 // Midnight Blue finish matches hero render
                                Circle()
                                    .fill(Color(hex: swatches[i]))
                                    .frame(width: 13, height: 13)
                                    .overlay(
                                        Circle().strokeBorder(selected ? theme.accent : Color.white.opacity(0.18), lineWidth: selected ? 2 : 1)
                                    )
                                    .scaleEffect(selected ? 1.18 : 1.0)
                            }
                        }
                        .padding(.top, 2)
                    }
                    .padding(.bottom, 2)

                    // Ambient Sound Control Card
                    VStack(alignment: .leading, spacing: 11) {
                        cardHeading("Ambient Sound Control")

                        HStack(spacing: isSignature ? 5 : 0) {
                            ancButton("Noise Canceling", icon: "waveform.badge.minus", active: true)
                            ancButton("Ambient", icon: "ear", active: false)
                            ancButton("Off", icon: "power", active: false)
                        }
                        .padding(isSignature ? 0 : 2.5)
                        .background(isSignature ? Color.clear : Color.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(isSignature ? Color.clear : theme.cardStroke, lineWidth: 1))
                    }
                    .padding(13)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))

                    // Listening Mode Card
                    VStack(alignment: .leading, spacing: 9) {
                        cardHeading("Listening Mode")
                        Text("Hardware spatial DSP controlled directly on your Sony headphones.")
                            .font(.system(size: 9.5))
                            .foregroundColor(theme.secondary)
                            .lineLimit(2)

                        VStack(spacing: 5) {
                            modeRow("Standard", sub: "Direct playback with equalizer", icon: "headphones", selected: true)
                            modeRow("Background Music", sub: "Spacious room acoustics", icon: "music.note.house", selected: false)
                            modeRow("Cinema", sub: "Wide 360-style spatial soundstage", icon: "film", selected: false)
                        }
                    }
                    .padding(13)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))
                }
                .frame(width: 300)

                // Right Column: Devices Card (top) + Equalizer Card (below)
                VStack(spacing: 14) {
                    // Devices Card (matches ContentView.devicesCard)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            cardHeading("Devices")
                            Spacer()
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 10.5, weight: .semibold))
                                .foregroundColor(theme.secondary)
                        }

                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text("Playback device")
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundColor(theme.primary)
                                Text("Switches automatically")
                                    .font(.system(size: 9.5))
                                    .foregroundColor(theme.secondary)
                            }
                            Spacer()
                            Text("Fix")
                                .font(.system(size: 10.5, weight: .semibold))
                                .foregroundColor(theme.primary)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 4)
                                .background(theme.raised, in: Capsule())
                                .overlay(Capsule().strokeBorder(theme.cardStroke, lineWidth: 1))
                        }

                        Text("CONNECTED")
                            .font(.system(size: 8.5, weight: .semibold))
                            .tracking(0.8)
                            .foregroundColor(theme.secondary.opacity(0.8))

                        VStack(spacing: 7) {
                            deviceRow("MacBook Pro", sub: "This Mac", icon: "laptopcomputer", playback: true)
                            deviceRow("iPhone", sub: nil, icon: "iphone", playback: false)
                        }
                    }
                    .padding(13)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))

                    // Equalizer Card (matches ContentView.equalizerCard)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            HStack(spacing: 6) {
                                cardHeading("Equalizer")
                                Text("10-band")
                                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(theme.raised, in: RoundedRectangle(cornerRadius: 4))
                                    .foregroundColor(theme.secondary)
                            }
                            Spacer()
                            HStack(spacing: 3) {
                                Image(systemName: "plus.circle")
                                Text("Save Preset")
                            }
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(theme.accent)
                        }

                        // Preview (VU bars in Signature, smooth spline otherwise)
                        if isSignature {
                            HStack(alignment: .bottom, spacing: 5) {
                                ForEach(eqBands.indices, id: \.self) { i in
                                    let norm = Double(eqBands[i]) / 12.0
                                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                                        .fill(theme.accent.opacity(0.55 + 0.4 * norm))
                                        .frame(maxWidth: .infinity)
                                        .frame(height: max(6, 6 + 34 * norm))
                                }
                            }
                            .frame(height: 44)
                            .padding(.horizontal, 4)
                        } else {
                            FrequencyCurveVisual(bands: eqBands, theme: theme)
                                .frame(height: 46)
                        }

                        // 3-Column EQ Profile Grid (matches ContentView 10-band grid)
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                            ForEach(presets, id: \.self) { name in
                                eqPresetPill(name, active: name == "Custom")
                            }
                        }

                        Divider().background(theme.cardStroke)

                        // Frequency Response Sliders
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Frequency Response")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(theme.primary)
                                Spacer()
                                HStack(spacing: 3) {
                                    Image(systemName: "arrow.counterclockwise")
                                    Text("Reset Flat")
                                }
                                .font(.system(size: 9, weight: .medium))
                                .foregroundColor(theme.secondary)
                            }

                            HStack(spacing: 2) {
                                ForEach(0..<labels.count, id: \.self) { i in
                                    StudioFaderVisual(label: labels[i], value: eqBands[i], theme: theme, compact: true)
                                }
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.black.opacity(0.35))
                                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(theme.cardStroke, lineWidth: 1))
                            )
                        }

                        // Clear Bass Recessed Pill
                        HStack(spacing: 8) {
                            HStack(spacing: 4) {
                                Image(systemName: "waveform.badge.plus")
                                    .font(.system(size: 9.5, weight: .semibold))
                                    .foregroundColor(theme.accent)
                                Text("Clear Bass")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(theme.primary)
                            }
                            .frame(width: 78, alignment: .leading)

                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2.5)
                                    .fill(Color.black.opacity(0.45))
                                    .frame(height: 4)
                                RoundedRectangle(cornerRadius: 2.5)
                                    .fill(theme.accent)
                                    .frame(width: 145, height: 4)
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(LinearGradient(colors: [theme.faderCapTop, theme.faderCapBottom], startPoint: .top, endPoint: .bottom))
                                    .frame(width: 13, height: 14)
                                    .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                                    .position(x: 145, y: 7)
                            }
                            .frame(height: 14)

                            Text("+4")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(theme.accentText)
                                .frame(width: 22, alignment: .trailing)
                        }
                        .padding(.vertical, 6)
                        .padding(.horizontal, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.black.opacity(0.35))
                                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(theme.cardStroke, lineWidth: 1))
                        )
                    }
                    .padding(13)
                    .background(theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 18)
            .padding(.top, 4)
        }
        .frame(width: 820, height: 675)
        .background(theme.background)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(theme.cardStroke, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.45), radius: 24, x: 0, y: 12)
    }

    private func roundIcon(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(theme.secondary)
            .frame(width: 26, height: 26)
            .background(theme.raised, in: Circle())
            .overlay(Circle().strokeBorder(theme.cardStroke, lineWidth: 1))
    }

    private func statusPill<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 8)
            .padding(.vertical, 3.5)
            .background(theme.raised, in: Capsule())
            .overlay(Capsule().strokeBorder(theme.cardStroke, lineWidth: 1))
    }

    private func cardHeading(_ title: String) -> some View {
        Text(isSignature ? title.uppercased() : title)
            .font(.system(size: isSignature ? 10 : 12.5, weight: .semibold))
            .tracking(isSignature ? 1.1 : 0)
            .foregroundColor(isSignature ? theme.secondary : theme.primary)
    }

    private func ancButton(_ title: String, icon: String, active: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: isSignature ? 14 : 6.5, style: .continuous)
        return HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 9.5, weight: .semibold))
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .frame(height: 26)
        .background(active ? theme.raised : Color.clear, in: shape)
        .overlay(shape.strokeBorder(active ? Color.white.opacity(0.14) : (isSignature ? theme.cardStroke : Color.clear), lineWidth: 1))
        .foregroundColor(active ? theme.primary : theme.secondary)
    }

    private func modeRow(_ name: String, sub: String, icon: String, selected: Bool) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundColor(selected ? theme.accentText : theme.secondary)
                .frame(width: 24, height: 24)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(selected ? theme.accent.opacity(0.18) : theme.raised))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(selected ? theme.accent.opacity(0.35) : theme.cardStroke.opacity(0.5), lineWidth: 1))

            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.system(size: 11, weight: selected ? .bold : .medium))
                    .foregroundColor(selected ? theme.primary : theme.primary.opacity(0.85))
                Text(sub)
                    .font(.system(size: 9))
                    .foregroundColor(theme.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if selected {
                Circle().fill(theme.accent).frame(width: 4.5, height: 4.5)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(selected ? theme.raised : Color.clear, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(selected ? Color.white.opacity(0.12) : theme.cardStroke.opacity(0.4), lineWidth: 1))
    }

    private func deviceRow(_ name: String, sub: String?, icon: String, playback: Bool) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(theme.primary)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(theme.primary)
                if let sub = sub {
                    Text(sub)
                        .font(.system(size: 9.5))
                        .foregroundColor(theme.accentText)
                }
            }
            Spacer()
            if playback {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 10))
                    .foregroundColor(theme.accent)
            }
            Image(systemName: "ellipsis")
                .font(.system(size: 10))
                .foregroundColor(theme.secondary)
        }
    }

    private func eqPresetPill(_ name: String, active: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: isSignature ? 13 : 6, style: .continuous)
        return Text(name)
            .font(.system(size: 10, weight: .medium))
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 5)
            .foregroundColor(active ? theme.primary : theme.secondary)
            .background(active ? theme.raised : Color.black.opacity(0.28), in: shape)
            .overlay(shape.strokeBorder(active ? Color.white.opacity(0.16) : (isSignature ? theme.cardStroke : Color.clear), lineWidth: 1))
    }
}

// MARK: - Menu Bar Quick Controls Popover (Matches real QuickControlsView.swift)
struct QuickControlsPopoverVisual: View {
    let theme: ShowcaseTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            // Header with StatusChips(showsMode: false)
            HStack(spacing: 12) {
                Image(nsImage: hpImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 50, height: 50)

                VStack(alignment: .leading, spacing: 5) {
                    Text("WH-1000XM6")
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(theme.primary)

                    HStack(spacing: 5) {
                        HStack(spacing: 3) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 8.5, weight: .semibold))
                                .foregroundColor(theme.accent)
                            Text("83%")
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundColor(theme.primary)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(theme.raised, in: Capsule())
                        .overlay(Capsule().strokeBorder(theme.cardStroke, lineWidth: 1))

                        Text("LDAC")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundColor(theme.primary)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(theme.raised, in: Capsule())
                            .overlay(Capsule().strokeBorder(theme.cardStroke, lineWidth: 1))
                    }
                }
            }

            // Segmented AmbientModeControl (fits cleanly on 1 line at 320pt)
            HStack(spacing: 0) {
                popoverBtn("Noise Canceling", icon: "waveform.badge.minus", active: true)
                popoverBtn("Ambient", icon: "ear", active: false)
                popoverBtn("Off", icon: "power", active: false)
            }
            .padding(2.5)
            .background(Color.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(theme.cardStroke, lineWidth: 1))

            // Compact Grouped Card (Listening Mode, Equalizer, Playback)
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "film")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(theme.accent)
                        .frame(width: 16)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Listening Mode")
                            .font(.system(size: 10))
                            .foregroundColor(theme.secondary)
                        Text("Cinema")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(theme.primary)
                    }
                    Spacer()
                    menuPill("Cinema")
                }

                Divider().background(theme.cardStroke)

                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Equalizer")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(theme.primary)
                        Text("Disabled in Cinema")
                            .font(.system(size: 9.5))
                            .foregroundColor(theme.secondary)
                    }
                    Spacer()
                    menuPill("Vocal")
                }
                .opacity(0.55)

                Divider().background(theme.cardStroke)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 9) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 11))
                            .foregroundColor(theme.accent)
                            .frame(width: 16)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Playing on")
                                .font(.system(size: 10))
                                .foregroundColor(theme.secondary)
                            Text("MacBook Pro")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(theme.primary)
                        }
                    }
                    Text("Pin to this Mac")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(theme.primary)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 4)
                        .background(theme.raised, in: Capsule())
                        .overlay(Capsule().strokeBorder(theme.cardStroke, lineWidth: 1))
                }
            }
            .padding(11)
            .background(theme.raised.opacity(0.45), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(theme.cardStroke, lineWidth: 1))

            Divider().background(theme.cardStroke)

            // Footer
            HStack {
                Text("Open SonyBridge")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(theme.accentText)
                Spacer()
                Text("Quit")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(theme.secondary)
            }
        }
        .padding(14)
        .frame(width: 320)
        .background(theme.background)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(theme.cardStroke, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 8)
    }

    private func menuPill(_ title: String) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(theme.primary)
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 8.5, weight: .semibold))
                .foregroundColor(theme.secondary)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(theme.raised, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(theme.cardStroke, lineWidth: 1))
    }

    private func popoverBtn(_ title: String, icon: String, active: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10, weight: .semibold))
            Text(title)
                .font(.system(size: 10.5, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .frame(height: 27)
        .background(active ? theme.raised : Color.clear, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(active ? Color.white.opacity(0.14) : Color.clear, lineWidth: 1))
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
                            HStack(spacing: 4) {
                                Circle().fill(Color.green).frame(width: 5, height: 5)
                                Text("Connected • LDAC")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(theme.secondary)
                            }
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
                        hudBtn("Ambient", icon: "ear", active: false)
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
        let presets = [
            "Off", "Custom", "Flat",
            "Cinema", "BGM Focus", "Concert Hall",
            "Voice & Speech", "Bass Boost", "Excited",
            "Vocal", "Treble", "Warm"
        ]
        HStack(alignment: .top, spacing: 24) {
            // Equalizer Window Card (matches ContentView.equalizerCard)
            VStack(alignment: .leading, spacing: 12) {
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
                    HStack(spacing: 4) {
                        Image(systemName: "plus.circle")
                        Text("Save Preset")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(theme.accent)
                }

                FrequencyCurveVisual(bands: [8, 9, 7, 5, 5, 6, 7, 7, 8, 7], theme: theme)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 7), GridItem(.flexible(), spacing: 7), GridItem(.flexible(), spacing: 7)], spacing: 7) {
                    ForEach(presets, id: \.self) { name in
                        let active = name == "Custom"
                        Text(name)
                            .font(.system(size: 11, weight: .medium))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .foregroundColor(active ? theme.primary : theme.secondary)
                            .background(active ? theme.raised : Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(active ? Color.white.opacity(0.16) : Color.clear, lineWidth: 1))
                    }
                }

                Divider().background(theme.cardStroke)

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

                HStack(spacing: 3) {
                    let labels = ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]
                    let bands = [8, 9, 7, 5, 5, 6, 7, 7, 8, 7]
                    ForEach(0..<labels.count, id: \.self) { i in
                        StudioFaderVisual(label: labels[i], value: bands[i], theme: theme)
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 6)
                .background(RoundedRectangle(cornerRadius: 9).fill(Color.black.opacity(0.35)).overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(theme.cardStroke, lineWidth: 1)))

                HStack(spacing: 10) {
                    HStack(spacing: 5) {
                        Image(systemName: "waveform.badge.plus").foregroundColor(theme.accent).font(.system(size: 11))
                        Text("Clear Bass").font(.system(size: 11, weight: .medium)).foregroundColor(theme.primary)
                    }
                    .frame(width: 85, alignment: .leading)

                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3).fill(Color.black.opacity(0.45)).frame(height: 5)
                        RoundedRectangle(cornerRadius: 3).fill(theme.accent).frame(width: 155, height: 5)
                        RoundedRectangle(cornerRadius: 3).fill(theme.faderCapTop).frame(width: 14, height: 16)
                            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                            .position(x: 155, y: 8)
                    }
                    .frame(height: 16)

                    Text("+4").font(.system(size: 10.5, weight: .bold, design: .monospaced)).foregroundColor(theme.accentText)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 10)
                .background(RoundedRectangle(cornerRadius: 9).fill(Color.black.opacity(0.35)).overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(theme.cardStroke, lineWidth: 1)))
            }
            .padding(18)
            .frame(width: 455)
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
                name: "Midnight Blue",
                badge: "DEFAULT",
                sub: "Matte obsidian surfaces with crisp sky-blue hardware telemetry",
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
                    Text("LDAC")
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundColor(theme.secondary)
                }

                // Calibrated Curve Visual (or bar VU meter in Sony Signature)
                if theme == .signatureGold {
                    HStack(alignment: .bottom, spacing: 4) {
                        ForEach(eqBands.indices, id: \.self) { i in
                            let norm = Double(eqBands[i]) / 12.0
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(theme.accent.opacity(0.55 + 0.4 * norm))
                                .frame(maxWidth: .infinity)
                                .frame(height: max(5, 5 + 29 * norm))
                        }
                    }
                    .frame(height: 38)
                } else {
                    FrequencyCurveVisual(bands: eqBands, theme: theme)
                        .frame(height: 38)
                }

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
        let shape = RoundedRectangle(cornerRadius: theme == .signatureGold ? 12 : 5, style: .continuous)
        return HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .semibold))
            Text(title)
                .font(.system(size: 9.5, weight: active ? .semibold : .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 24)
        .background(active ? theme.raised : Color.clear, in: shape)
        .overlay(shape.strokeBorder(active ? Color.white.opacity(0.12) : (theme == .signatureGold ? theme.cardStroke : Color.clear), lineWidth: 0.8))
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
                        Text("SonyBridge")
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
