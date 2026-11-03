//
//  Theme.swift
//  The app's three looks: palettes, the shared card and control styles, and the theme-specific drawings.
//

import SwiftUI
import AppKit

enum AppTheme: String, CaseIterable, Identifiable {
    case refinedDark, nativeGlass, sonySignature

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .refinedDark: return "Midnight Blue"
        case .nativeGlass: return "Native Glass"
        case .sonySignature: return "Sony Signature"
        }
    }

    // Native Glass follows the system appearance; the other two are designed dark-only.
    var colorScheme: ColorScheme? { self == .nativeGlass ? nil : .dark }

    static let storageKey = "appTheme"

    static var stored: AppTheme {
        UserDefaults.standard.string(forKey: storageKey).flatMap(AppTheme.init(rawValue:)) ?? .refinedDark
    }

    // Applied app-wide so the window, its popovers and the menu-bar panel all follow the theme. Not
    // .preferredColorScheme: on macOS, once it has forced a window dark, setting it back to nil doesn't
    // return the window to the system appearance, so Native Glass would stay dark until relaunch.
    func applyToApp() {
        NSApp.appearance = colorScheme == .dark ? NSAppearance(named: .darkAqua) : nil
    }

    // Sony Signature changes shapes as well as colors: pill buttons, uppercase tracked labels,
    // monospaced numbers, EQ as bars and rings behind the product.
    var isSignature: Bool { self == .sonySignature }

    func palette(_ scheme: ColorScheme) -> Palette {
        switch self {
        case .refinedDark: return .refinedDark
        case .nativeGlass: return scheme == .dark ? .glassDark : .glassLight
        case .sonySignature: return .sonySignature
        }
    }
}

struct Palette {
    let background: AnyShapeStyle
    let card: AnyShapeStyle
    let cardStroke: Color
    let raised: AnyShapeStyle   // status chips and round icon buttons
    let track: Color            // recessed fill behind mode segments and idle EQ presets
    let primary: Color
    let secondary: Color
    let accent: Color
    let accentText: Color
    let onAccent: Color
    let danger: Color
    let selectedFill: Color
    let selectedText: Color
    let selectedStroke: Color
    let selectedShadow: Color
    let glow: Color             // light behind the product image
}

extension Palette {
    static let refinedDark: Palette = {
        let electricBlue = Color(hex: 0x38bdf8)
        let cobaltBlue = Color(hex: 0x2563eb)
        return Palette(
            background: AnyShapeStyle(Color(hex: 0x090d16)),
            card: AnyShapeStyle(LinearGradient(colors: [Color(hex: 0x111827), Color(hex: 0x0c121e)],
                                               startPoint: .top, endPoint: .bottom)),
            cardStroke: Color(hex: 0x1e293b),
            raised: AnyShapeStyle(Color(hex: 0x162032)),
            track: Color.black.opacity(0.4),
            primary: Color(hex: 0xf1f5f9),
            secondary: Color(hex: 0x94a3b8),
            accent: electricBlue,
            accentText: Color(hex: 0x60a5fa),
            onAccent: .white,
            danger: Color.red.opacity(0.9),
            selectedFill: cobaltBlue,
            selectedText: .white,
            selectedStroke: electricBlue.opacity(0.5),
            selectedShadow: cobaltBlue.opacity(0.45),
            glow: electricBlue.opacity(0.35)
        )
    }()

    static let glassLight = glass(dark: false)
    static let glassDark = glass(dark: true)

    private static func glass(dark: Bool) -> Palette {
        // controlAccentColor rather than Color.accentColor, which would resolve through the
        // .accentColor(_:) the controls are given from this palette.
        let accent = Color(NSColor.controlAccentColor)
        return Palette(
            background: AnyShapeStyle(LinearGradient(
                colors: dark ? [Color(hex: 0x1a1d26), Color(hex: 0x15161b), Color(hex: 0x1c1924)]
                             : [Color(hex: 0xdfe6f3), Color(hex: 0xeef0f6), Color(hex: 0xe6e2f0)],
                startPoint: .topLeading, endPoint: .bottomTrailing)),
            // ponytail: materials, not .glassEffect(); switch to .glassEffect() behind `if #available(macOS 26, *)`
            // once the project builds with the macOS 26+ SDK in Xcode.
            card: AnyShapeStyle(.regularMaterial),
            cardStroke: Color.white.opacity(dark ? 0.1 : 0.8),
            raised: AnyShapeStyle(.thinMaterial),
            track: dark ? Color.black.opacity(0.25) : Color.gray.opacity(0.16),
            primary: .primary,
            secondary: .secondary,
            accent: accent,
            accentText: accent,
            onAccent: .white,
            danger: .red,
            selectedFill: dark ? Color.white.opacity(0.2) : .white,
            selectedText: dark ? .primary : accent,
            selectedStroke: .clear,
            selectedShadow: Color.black.opacity(dark ? 0.3 : 0.12),
            glow: Color.white.opacity(dark ? 0.12 : 0.95)
        )
    }

    static let sonySignature: Palette = {
        let amber = Color(hex: 0xffa032)
        let amberText = Color(hex: 0xffb456)
        return Palette(
            background: AnyShapeStyle(Color(hex: 0x050505)),
            card: AnyShapeStyle(Color(hex: 0x101010)),
            cardStroke: Color(hex: 0x1f1f1f),
            raised: AnyShapeStyle(Color.clear),
            track: .clear,
            primary: .white,
            secondary: Color(hex: 0x8a8a8a),
            accent: amber,
            accentText: amberText,
            onAccent: .black,
            danger: Color.red.opacity(0.9),
            selectedFill: amber.opacity(0.14),
            selectedText: amberText,
            selectedStroke: amber,
            selectedShadow: .clear,
            glow: amber.opacity(0.22)
        )
    }()
}

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue = AppTheme.refinedDark
}

extension EnvironmentValues {
    var appTheme: AppTheme {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}

private struct ThemedCard: ViewModifier {
    let compact: Bool

    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let palette = theme.palette(colorScheme)
        let shape = RoundedRectangle(cornerRadius: compact ? 12 : 16, style: .continuous)
        let strokeStyle: AnyShapeStyle = theme.isSignature ?
            AnyShapeStyle(palette.cardStroke) :
            AnyShapeStyle(LinearGradient(
                colors: [
                    Color.white.opacity(colorScheme == .dark ? 0.14 : 0.65),
                    palette.cardStroke,
                    palette.cardStroke.opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
        return content
            .padding(compact ? 12 : 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(palette.card, in: shape)
            .overlay(shape.strokeBorder(strokeStyle, lineWidth: 1))
            .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.35 : 0.08), radius: compact ? 6 : 10, x: 0, y: compact ? 2 : 4)
    }
}

// Selected/idle look shared by the mode control and the EQ presets: pills in Sony Signature, rounded
// segments otherwise. Pills must be a real Capsule: a continuous RoundedRectangle with a radius near half
// the height has no room for its corner curves and renders flat-sided ends.
private struct Selectable: ViewModifier {
    let selected: Bool
    let filledWhenIdle: Bool

    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder
    func body(content: Content) -> some View {
        if theme.isSignature {
            chrome(content, in: Capsule())
        } else {
            chrome(content, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    // The content shape keeps clear (idle) segments clickable.
    private func chrome<S: InsettableShape>(_ content: Content, in shape: S) -> some View {
        let palette = theme.palette(colorScheme)
        return content
            .foregroundColor(selected ? palette.selectedText : palette.secondary)
            .background(selected ? palette.selectedFill : (filledWhenIdle ? palette.track : .clear), in: shape)
            .overlay(shape.strokeBorder(selected ? palette.selectedStroke
                                        : (theme.isSignature ? palette.cardStroke : .clear), lineWidth: 1))
            .contentShape(shape)
    }
}

extension View {
    // compact: the menu-bar panel's tighter card.
    func themedCard(compact: Bool = false) -> some View { modifier(ThemedCard(compact: compact)) }

    func selectable(_ selected: Bool, filledWhenIdle: Bool = false) -> some View {
        modifier(Selectable(selected: selected, filledWhenIdle: filledWhenIdle))
    }
}

// Label on the left, switch on the trailing edge, so every switch lines up.
// The title stays on the hidden Toggle label for VoiceOver.
struct SwitchRow<Label: View>: View {
    private let title: String
    private let isOn: Binding<Bool>
    private let label: Label

    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    init(_ title: String, isOn: Binding<Bool>, @ViewBuilder label: () -> Label) {
        self.title = title
        self.isOn = isOn
        self.label = label()
    }

    var body: some View {
        HStack {
            label
            Spacer()
            Toggle(title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: theme.palette(colorScheme).accent))
        }
    }
}

// Small secondary action, e.g. Fix / Unfix playback.
struct CapsuleButton: View {
    private let title: String
    private let action: () -> Void

    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        let palette = theme.palette(colorScheme)
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(palette.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(palette.raised, in: Capsule())
                .overlay(Capsule().strokeBorder(palette.cardStroke, lineWidth: 1))
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Light behind the product image: an acoustic soundstage spotlight with subtle resonance rings.
struct HeroBackdrop: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let palette = theme.palette(colorScheme)
        ZStack {
            if theme.isSignature {
                Circle()
                    .fill(RadialGradient(colors: [palette.glow.opacity(0), palette.glow],
                                         center: .center, startRadius: 40, endRadius: 105))
                ForEach(0..<3) { ring in
                    Circle()
                        .strokeBorder(palette.accent.opacity(0.3 - Double(ring) * 0.08), lineWidth: 1)
                        .frame(width: 210 - CGFloat(ring) * 24, height: 210 - CGFloat(ring) * 24)
                }
            } else {
                // Multi-layered acoustic lighting aura
                Circle()
                    .fill(RadialGradient(colors: [palette.glow, palette.glow.opacity(0)],
                                         center: .center, startRadius: 10, endRadius: 105))
                Circle()
                    .strokeBorder(palette.accent.opacity(0.12), lineWidth: 1)
                    .frame(width: 170, height: 170)
                Circle()
                    .strokeBorder(palette.accent.opacity(0.06), lineWidth: 1)
                    .frame(width: 210, height: 210)
            }
        }
        .frame(width: 210, height: 210)
    }
}

// Visual spectrum display: calibrated frequency grid with luminous curve and band nodes, or VU meter bars in Signature.
struct EQPreview: View {
    let bands: [Int]
    let range: ClosedRange<Double>

    @Environment(\.appTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let accent = theme.palette(colorScheme).accent
        let span = max(range.upperBound - range.lowerBound, 1)
        let levels = bands.map { min(max((Double($0) - range.lowerBound) / span, 0), 1) }

        Group {
            if theme.isSignature {
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(levels.indices, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(accent.opacity(0.5 + 0.45 * levels[i]))
                            .frame(maxWidth: 34)
                            .frame(height: max(6, 6 + 46 * levels[i]))
                            .frame(maxWidth: .infinity)
                            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: levels[i])
                    }
                }
            } else {
                ZStack {
                    // Spectrum analyzer reference grid
                    GeometryReader { geo in
                        let w = geo.size.width
                        let h = geo.size.height

                        // 0 dB reference line (mid-scale)
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: h / 2))
                            p.addLine(to: CGPoint(x: w, y: h / 2))
                        }
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                        .foregroundColor(Color.white.opacity(0.1))

                        // Vertical frequency guidelines (at 25%, 50%, 75%)
                        ForEach([0.25, 0.5, 0.75], id: \.self) { frac in
                            Path { p in
                                p.move(to: CGPoint(x: w * frac, y: 0))
                                p.addLine(to: CGPoint(x: w * frac, y: h))
                            }
                            .stroke(Color.white.opacity(0.06), lineWidth: 1)
                        }
                    }

                    // Ethereal luminous area under curve
                    EQCurve(levels: levels, closed: true)
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.28), accent.opacity(0.02)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                    // Precision smooth curve stroke
                    EQCurve(levels: levels, closed: false)
                        .stroke(accent, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))

                    // Frequency band node markers
                    GeometryReader { geo in
                        let w = geo.size.width
                        let h = geo.size.height
                        let inset: CGFloat = 4
                        let step = levels.count > 1 ? (w - 2 * inset) / CGFloat(levels.count - 1) : 0
                        ForEach(levels.indices, id: \.self) { i in
                            let x = inset + CGFloat(i) * step
                            let y = h - inset - CGFloat(levels[i]) * (h - 2 * inset)
                            Circle()
                                .fill(Color.white)
                                .frame(width: 4, height: 4)
                                .shadow(color: accent, radius: 2.5)
                                .position(x: x, y: y)
                        }
                    }
                }
            }
        }
        .frame(height: 56, alignment: .bottom)
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }
}

// Levels are 0...1, spread evenly left to right. Horizontal tangents at each band keep the curve
// from overshooting between them.
private struct EQCurve: Shape {
    let levels: [Double]
    let closed: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let levels = self.levels.count == 1 ? self.levels + self.levels : self.levels
        guard levels.count > 1 else { return path }
        let inset: CGFloat = 4
        let step = (rect.width - 2 * inset) / CGFloat(levels.count - 1)
        let points = levels.enumerated().map { i, level in
            CGPoint(x: rect.minX + inset + CGFloat(i) * step,
                    y: rect.maxY - inset - CGFloat(level) * (rect.height - 2 * inset))
        }
        path.move(to: points[0])
        for (from, to) in zip(points, points.dropFirst()) {
            let midX = (from.x + to.x) / 2
            path.addCurve(to: to, control1: CGPoint(x: midX, y: from.y), control2: CGPoint(x: midX, y: to.y))
        }
        if closed {
            path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

// MARK: - Studio Grade Hardware Controls

/// Vertical studio fader channel strip for multi-band graphic equalizers.
struct StudioFader: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let raw: Bool
    let accentColor: Color
    let palette: Palette
    var onCommit: (() -> Void)? = nil

    @State private var isDragging = false
    @State private var isHovered = false

    private var normalizedValue: Double {
        let span = max(range.upperBound - range.lowerBound, 1)
        return min(max((value - range.lowerBound) / span, 0), 1)
    }

    private var centerNormalized: Double {
        let centerVal = raw ? 6.0 : 0.0
        let span = max(range.upperBound - range.lowerBound, 1)
        return (centerVal - range.lowerBound) / span
    }

    var body: some View {
        VStack(spacing: 5) {
            // Frequency label at top
            Text(label)
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(isDragging ? accentColor : palette.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            // Fader channel track & thumb
            GeometryReader { geo in
                let trackHeight = geo.size.height
                let trackWidth = geo.size.width
                let thumbHeight: CGFloat = 14
                let thumbWidth = min(max(trackWidth - 2, 16), 26)
                let availableTravel = max(trackHeight - thumbHeight, 1)
                let thumbY = (1.0 - normalizedValue) * availableTravel
                let centerY = (1.0 - centerNormalized) * availableTravel + thumbHeight / 2

                ZStack(alignment: .top) {
                    // Recessed channel slot
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(Color.black.opacity(0.55))
                        .frame(width: 5, height: trackHeight)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
                        )

                    // Center reference notch (0 dB / Step 6)
                    Rectangle()
                        .fill(palette.secondary.opacity(0.45))
                        .frame(width: 12, height: 1)
                        .position(x: trackWidth / 2, y: centerY)

                    // Active illuminated level strip (bi-directional from center)
                    let barTop = min(centerY, thumbY + thumbHeight / 2)
                    let barHeight = abs(centerY - (thumbY + thumbHeight / 2))
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(accentColor.opacity(isDragging ? 0.95 : 0.7))
                        .frame(width: 3, height: max(barHeight, 0))
                        .position(x: trackWidth / 2, y: barTop + barHeight / 2)

                    // Studio Fader Cap / Thumb
                    ZStack {
                        // Cap body with metallic bevel
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        isDragging ? Color(hex: 0x475569) : (isHovered ? Color(hex: 0x334155) : Color(hex: 0x1e293b)),
                                        Color(hex: 0x0f172a)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: Color.black.opacity(0.55), radius: 2.5, x: 0, y: 1.5)

                        // Hairline specular border
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .strokeBorder(
                                isDragging ? accentColor : (isHovered ? Color.white.opacity(0.35) : Color.white.opacity(0.18)),
                                lineWidth: 1
                            )

                        // Center hairline indicator
                        Rectangle()
                            .fill(isDragging ? accentColor : Color.white.opacity(0.9))
                            .frame(width: max(thumbWidth - 6, 8), height: 1.5)
                    }
                    .frame(width: thumbWidth, height: thumbHeight)
                    .position(x: trackWidth / 2, y: thumbY + thumbHeight / 2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            isDragging = true
                            let clampedY = min(max(thumbHeight / 2, gesture.location.y), trackHeight - thumbHeight / 2)
                            let travelY = clampedY - thumbHeight / 2
                            let progress = availableTravel > 0 ? 1.0 - (travelY / availableTravel) : 0.5
                            let rawVal = range.lowerBound + progress * (range.upperBound - range.lowerBound)
                            let stepped = (rawVal / step).rounded() * step
                            let clamped = min(max(range.lowerBound, stepped), range.upperBound)
                            if value != clamped {
                                value = clamped
                                onCommit?()
                            }
                        }
                        .onEnded { _ in
                            isDragging = false
                            onCommit?()
                        }
                )
                .onTapGesture(count: 2) {
                    let centerVal = raw ? 6.0 : 0.0
                    value = centerVal
                    onCommit?()
                }
                .onHover { hovering in
                    isHovered = hovering
                }
            }
            .frame(height: 105)

            // Live value readout at bottom
            let intVal = Int(value.rounded())
            let displayVal = raw ? "\(intVal)" : "\(intVal > 0 ? "+" : "")\(intVal)"
            Text(displayVal)
                .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                .foregroundColor(isDragging ? accentColor : (intVal == (raw ? 6 : 0) ? palette.secondary.opacity(0.65) : palette.primary))
                .frame(height: 13)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) frequency band")
        .accessibilityValue(raw ? "\(Int(value.rounded()))" : "\(Int(value.rounded())) decibels")
        .accessibilityAdjustableAction { direction in
            let centerVal = raw ? 6.0 : 0.0
            switch direction {
            case .increment:
                value = min(value + step, range.upperBound)
            case .decrement:
                value = max(value - step, range.lowerBound)
            @unknown default:
                value = centerVal
            }
            onCommit?()
        }
    }
}

/// Horizontal hardware-calibrated slider with recessed track, optional step ticks, and tactile thumb.
struct StudioSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let accentColor: Color
    let palette: Palette
    var showsTicks: Bool = false
    var totalTicks: Int = 20
    var onCommit: (() -> Void)? = nil

    @State private var isDragging = false
    @State private var isHovered = false

    private var normalized: Double {
        let span = max(range.upperBound - range.lowerBound, 1)
        return min(max((value - range.lowerBound) / span, 0), 1)
    }

    var body: some View {
        GeometryReader { geo in
            let trackWidth = geo.size.width
            let trackHeight = geo.size.height
            let thumbWidth: CGFloat = 16
            let availableTravel = max(trackWidth - thumbWidth, 1)
            let thumbX = normalized * availableTravel + thumbWidth / 2

            ZStack(alignment: .leading) {
                // Background Track Groove
                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                    .fill(Color.black.opacity(0.45))
                    .frame(height: 6)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
                    )

                // Optional Step Ticks
                if showsTicks && totalTicks > 1 {
                    HStack(spacing: 0) {
                        ForEach(0..<totalTicks, id: \.self) { i in
                            if i > 0 { Spacer() }
                            let isMajor = (i + 1) % 5 == 0 || i == 0
                            Rectangle()
                                .fill(Color.white.opacity(isMajor ? 0.25 : 0.08))
                                .frame(width: 1, height: isMajor ? 8 : 4)
                        }
                    }
                    .frame(width: trackWidth, height: trackHeight)
                }

                // Active Filled Track
                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                    .fill(accentColor)
                    .frame(width: max(thumbX, 3), height: 6)

                // Tactile Draggable Thumb
                ZStack {
                    RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    isDragging ? Color(hex: 0x475569) : (isHovered ? Color(hex: 0x334155) : Color(hex: 0x1e293b)),
                                    Color(hex: 0x0f172a)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: Color.black.opacity(0.5), radius: 2.5, x: 0, y: 1.5)

                    RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                        .strokeBorder(
                            isDragging ? accentColor : (isHovered ? Color.white.opacity(0.4) : Color.white.opacity(0.2)),
                            lineWidth: 1
                        )

                    // Vertical center grip line
                    Rectangle()
                        .fill(isDragging ? accentColor : Color.white.opacity(0.9))
                        .frame(width: 1.5, height: 11)
                }
                .frame(width: thumbWidth, height: 18)
                .position(x: thumbX, y: trackHeight / 2)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        isDragging = true
                        let clampedX = min(max(thumbWidth / 2, gesture.location.x), trackWidth - thumbWidth / 2)
                        let travelX = clampedX - thumbWidth / 2
                        let progress = availableTravel > 0 ? travelX / availableTravel : 0.0
                        let rawVal = range.lowerBound + progress * (range.upperBound - range.lowerBound)
                        let stepped = (rawVal / step).rounded() * step
                        let clamped = min(max(range.lowerBound, stepped), range.upperBound)
                        if value != clamped {
                            value = clamped
                            onCommit?()
                        }
                    }
                    .onEnded { _ in
                        isDragging = false
                        onCommit?()
                    }
            )
            .onHover { hovering in
                isHovered = hovering
            }
        }
        .frame(height: 22)
    }
}

// Mini preview for the theme picker. Native Glass is shown in its light look.
struct ThemeSwatch: View {
    let theme: AppTheme

    var body: some View {
        let palette = theme.palette(.light)
        let bar = RoundedRectangle(cornerRadius: 3, style: .continuous)
        VStack(alignment: .leading, spacing: 6) {
            bar.fill(palette.cardStroke).frame(height: 8)
            bar.fill(palette.accent).frame(width: 24, height: 8)
            bar.fill(palette.cardStroke).frame(height: 8)
        }
        .padding(8)
        .frame(height: 56)
        .background(palette.background, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}
