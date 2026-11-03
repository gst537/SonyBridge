import AppKit
import SwiftUI

// MARK: - Asset Loader
let hpPath = "Client/macos/Assets.xcassets/wh-1000xm6.imageset/wh-1000xm6.png"
let hpImage = NSImage(contentsOfFile: hpPath) ?? NSImage()

// MARK: - Theme & Colors
let bgObsidian = Color(red: 10/255, green: 13/255, blue: 20/255)
let cardBg = Color(red: 18/255, green: 24/255, blue: 38/255)
let cardStroke = Color(white: 1.0, opacity: 0.12)
let accentBlue = Color(red: 59/255, green: 130/255, blue: 246/255)
let greenBattery = Color(red: 52/255, green: 211/255, blue: 153/255)
let textMuted = Color(red: 156/255, green: 163/255, blue: 175/255)

// MARK: - Component 1: Dynamic Island & Notch HUD
struct DynamicNotchView: View {
    var expanded: Bool
    var ancMode: Int // 0: NC, 1: Ambient, 2: Off

    var body: some View {
        VStack(spacing: 0) {
            // macOS Bezel with Notch
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(red: 16/255, green: 20/255, blue: 30/255))
                    .frame(width: 580, height: 38)
                    .overlay(
                        HStack {
                            Text("   File   Edit   View   Window   Help")
                                .font(.system(size: 13, weight: .regular))
                                .foregroundColor(Color(white: 0.65))
                                .padding(.leading, 18)
                            Spacer()
                            HStack(spacing: 12) {
                                Image(systemName: "headphones")
                                Text("XM6 Hub")
                                Image(systemName: "battery.100")
                                    .foregroundColor(greenBattery)
                                Text("100%")
                                Text("Tue 12:20 PM")
                            }
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Color(white: 0.75))
                            .padding(.trailing, 18)
                        }
                    )

                // The MacBook Hardware Notch
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color.black)
                    .frame(width: 170, height: 28)
            }

            // Drop-down Island
            if !expanded {
                HStack(spacing: 12) {
                    Image(nsImage: hpImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 1) {
                        Text("Sony WH-1000XM6")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        Text("Connected • BGM Focus")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(accentBlue)
                    }

                    Spacer()

                    HStack(spacing: 5) {
                        Image(systemName: "battery.100")
                            .foregroundColor(greenBattery)
                            .font(.system(size: 13))
                        Text("100%")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 16)
                .frame(width: 340, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color(red: 12/255, green: 15/255, blue: 24/255))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.6), radius: 16, x: 0, y: 8)
                .padding(.top, 2)
            } else {
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Image(nsImage: hpImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 40, height: 40)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Sony WH-1000XM6")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                            HStack(spacing: 6) {
                                Text("Acoustic Staging: BGM Focus")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(accentBlue)
                                Text("•")
                                    .foregroundColor(textMuted)
                                Text("LDAC 990 kbps")
                                    .font(.system(size: 11, weight: .regular))
                                    .foregroundColor(textMuted)
                            }
                        }

                        Spacer()

                        HStack(spacing: 5) {
                            Image(systemName: "battery.100")
                                .foregroundColor(greenBattery)
                            Text("100%")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }

                    // 3-Way Mode Switcher
                    HStack(spacing: 8) {
                        modeButton("Noise Canceling", icon: "waveform.path.ecg", selected: ancMode == 0)
                        modeButton("Ambient Sound", icon: "ear", selected: ancMode == 1)
                        modeButton("Off", icon: "speaker.slash", selected: ancMode == 2)
                    }
                }
                .padding(14)
                .frame(width: 420)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color(red: 12/255, green: 16/255, blue: 26/255))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.7), radius: 20, x: 0, y: 10)
                .padding(.top, 2)
            }
        }
        .frame(width: 580, height: expanded ? 200 : 120)
        .background(Color.clear)
    }

    private func modeButton(_ title: String, icon: String, selected: Bool) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(title)
                .font(.system(size: 12, weight: .semibold))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 34)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(selected ? accentBlue : Color(white: 1.0, opacity: 0.08))
        )
        .foregroundColor(selected ? .white : textMuted)
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(selected ? Color.white.opacity(0.25) : Color.white.opacity(0.06), lineWidth: 1)
        )
    }
}

// MARK: - Component 2: Studio 10-Band EQ & Quick Controls Showcase
struct StudioShowcaseView: View {
    let bands: [(String, Double)] = [
        ("31", 3.0), ("63", 4.0), ("125", 2.0), ("250", 0.0), ("500", -1.0),
        ("1k", 0.5), ("2k", 2.0), ("4k", 3.5), ("8k", 1.5), ("16k", -0.5)
    ]

    var body: some View {
        ZStack {
            bgObsidian

            HStack(spacing: 24) {
                // Left: 10-Band EQ Card
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Studio 10-Band Equalizer")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.white)
                            Text("Hardware DSP Modulation • WH-1000XM6")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(textMuted)
                        }
                        Spacer()
                        Text("BGM Focus")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(accentBlue)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(accentBlue.opacity(0.2))
                            .clipShape(Capsule())
                    }

                    // Curve Visualizer
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.black.opacity(0.45))
                            .frame(height: 60)

                        HStack(spacing: 0) {
                            ForEach(0..<bands.count, id: \.self) { i in
                                VStack {
                                    Spacer()
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(
                                            LinearGradient(
                                                colors: [accentBlue, accentBlue.opacity(0.3)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(width: 8, height: CGFloat(30 + bands[i].1 * 3.2))
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.horizontal, 12)
                    }

                    // 10 Frequency Sliders
                    HStack(spacing: 8) {
                        ForEach(bands, id: \.0) { band in
                            VStack(spacing: 6) {
                                Text(String(format: "%+.0f", band.1))
                                    .font(.system(size: 10, weight: .heavy))
                                    .foregroundColor(accentBlue)

                                ZStack(alignment: .bottom) {
                                    Capsule()
                                        .fill(Color(white: 1.0, opacity: 0.12))
                                        .frame(width: 4, height: 75)
                                    Capsule()
                                        .fill(accentBlue)
                                        .frame(width: 4, height: CGFloat(37.5 + band.1 * 3.5))
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 14, height: 14)
                                        .shadow(color: Color.black.opacity(0.4), radius: 3)
                                        .offset(y: -CGFloat(37.5 + band.1 * 3.5) + 7)
                                }
                                .frame(height: 75)

                                Text(band.0)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(textMuted)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }

                    // Listening Mode Presets
                    HStack(spacing: 6) {
                        ForEach(["Standard", "Cinema", "BGM Focus", "Concert Hall", "Voice"], id: \.self) { mode in
                            let sel = mode == "BGM Focus"
                            Text(mode)
                                .font(.system(size: 11, weight: sel ? .heavy : .medium))
                                .foregroundColor(sel ? .white : textMuted)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(sel ? accentBlue : Color(white: 1.0, opacity: 0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                    }
                }
                .padding(18)
                .frame(width: 460)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(cardBg)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(cardStroke, lineWidth: 1)
                )

                // Right: Quick Controls Popover
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        Image(nsImage: hpImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 44, height: 44)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("WH-1000XM6")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.white)
                            Text("Midnight Blue • Connected")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(greenBattery)
                        }
                    }

                    Divider().background(Color.white.opacity(0.1))

                    Text("LISTENING MODE")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundColor(textMuted)

                    VStack(spacing: 8) {
                        quickRow(icon: "waveform.path.ecg", title: "Noise Canceling", subtitle: "Full Acoustic Isolation", active: true)
                        quickRow(icon: "ear", title: "Ambient Sound", subtitle: "Level 14 • Voice Focus", active: false)
                    }

                    Divider().background(Color.white.opacity(0.1))

                    HStack {
                        Label("Polite Multipoint", systemImage: "arrow.triangle.2.circlepath")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Text("Active on Mac")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(accentBlue)
                    }
                }
                .padding(18)
                .frame(width: 290)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(cardBg)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(cardStroke, lineWidth: 1)
                )
            }
            .padding(24)
        }
        .frame(width: 820, height: 380)
    }

    private func quickRow(icon: String, title: String, subtitle: String, active: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(active ? .white : accentBlue)
                .frame(width: 28, height: 28)
                .background(active ? accentBlue : accentBlue.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(textMuted)
            }
            Spacer()
            if active {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(accentBlue)
            }
        }
        .padding(10)
        .background(active ? Color(white: 1.0, opacity: 0.08) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Component 3: 1280x640 OpenGraph Social Preview
struct SocialCardView: View {
    var body: some View {
        ZStack {
            // Dark luxury gradient
            LinearGradient(
                colors: [
                    Color(red: 8/255, green: 11/255, blue: 18/255),
                    Color(red: 15/255, green: 22/255, blue: 38/255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Ambient glow
            RadialGradient(
                colors: [accentBlue.opacity(0.3), Color.clear],
                center: .init(x: 0.8, y: 0.5),
                startRadius: 20,
                endRadius: 400
            )

            HStack(spacing: 40) {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 12) {
                            Text("XM6 Hub")
                                .font(.system(size: 48, weight: .heavy))
                                .foregroundColor(.white)
                            Text("v1.0")
                                .font(.system(size: 14, weight: .heavy))
                                .foregroundColor(accentBlue)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(accentBlue.opacity(0.25))
                                .clipShape(Capsule())
                        }

                        Text("AirPods-Style Native Companion for Sony Headphones on macOS")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Color(red: 203/255, green: 213/255, blue: 225/255))
                    }

                    // Notch Preview Inset
                    HStack(spacing: 12) {
                        Image(nsImage: hpImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 32, height: 32)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Sony WH-1000XM6")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Text("Dynamic Island HUD • 100% 🔋")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(greenBattery)
                        }
                        Spacer()
                        Text("Connected")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(accentBlue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(accentBlue.opacity(0.18))
                            .clipShape(Capsule())
                    }
                    .padding(12)
                    .frame(width: 380)
                    .background(Color(red: 17/255, green: 24/255, blue: 39/255, opacity: 0.9))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(cardStroke, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    // Feature tags
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            badge("🏝️ Dynamic Notch HUD")
                            badge("🎛️ 10-Band Hardware EQ")
                            badge("🎧 5 Listening Modes")
                        }
                        HStack(spacing: 10) {
                            badge("⚡ One-Command Install")
                            badge("🤝 Polite Multipoint")
                            badge(" 100% Swift & SwiftUI")
                        }
                    }
                }
                .frame(maxWidth: 620)

                Spacer()

                // Headphones Hero
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [accentBlue.opacity(0.35), Color.clear],
                                center: .center,
                                startRadius: 20,
                                endRadius: 220
                            )
                        )
                        .frame(width: 400, height: 400)

                    Image(nsImage: hpImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 440, height: 440)
                        .shadow(color: Color.black.opacity(0.6), radius: 24, x: 0, y: 12)
                }
                .frame(width: 460)
            }
            .padding(60)
        }
        .frame(width: 1280, height: 640)
    }

    private func badge(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(Color(white: 0.9))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Color(white: 1.0, opacity: 0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

// MARK: - @main Entry Point
@main
struct AppRenderer {
    @MainActor
    static func main() {
        print("🎨 Compiling and rendering Retina 2x visual assets...")

        // 1. Social Preview Banner
        save(SocialCardView(), to: "docs/social-preview.png", scale: 1.0)

        // 2. Dynamic Notch HUD (Compact & Expanded)
        save(DynamicNotchView(expanded: false, ancMode: 0), to: "docs/hud-compact.png", scale: 2.0)
        save(DynamicNotchView(expanded: true, ancMode: 0), to: "docs/hud-expanded.png", scale: 2.0)

        // 3. Studio 10-Band EQ & Quick Controls Showcase
        save(StudioShowcaseView(), to: "docs/studio-showcase.png", scale: 2.0)

        // 4. Frames for animated demo GIF
        for (i, (exp, anc)) in [(false, 0), (true, 0), (true, 1), (true, 2), (false, 0)].enumerated() {
            save(DynamicNotchView(expanded: exp, ancMode: anc), to: "/tmp/hud_anim_\(i).png", scale: 2.0)
        }

        print("✨ Done rendering with SwiftUI ImageRenderer!")
    }

    @MainActor
    static func save<V: View>(_ view: V, to path: String, scale: CGFloat = 2.0) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let cgImage = renderer.cgImage else {
            print("❌ Failed to render cgImage for \(path)")
            return
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        guard let data = rep.representation(using: .png, properties: [:]) else { return }
        try? data.write(to: URL(fileURLWithPath: path))
        print("✅ Saved \(path) (\(data.count) bytes)")
    }
}
