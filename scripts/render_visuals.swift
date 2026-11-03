import AppKit
import SwiftUI

// MARK: - Asset Loader
let hpPath = "Client/macos/Assets.xcassets/wh-1000xm6.imageset/wh-1000xm6.png"
let hpImage = NSImage(contentsOfFile: hpPath) ?? NSImage()

// MARK: - Clean Human Palette (No neon AI slop, pure macOS Dark System Materials)
let bgGraphite = Color(red: 22/255, green: 24/255, blue: 29/255)
let surfaceElevated = Color(red: 28/255, green: 32/255, blue: 40/255)
let borderSubtle = Color(white: 1.0, opacity: 0.10)
let textPrimary = Color(white: 0.95)
let textSecondary = Color(red: 156/255, green: 163/255, blue: 175/255)
let textTertiary = Color(red: 107/255, green: 114/255, blue: 128/255)
let appleBlue = Color(red: 0/255, green: 122/255, blue: 255/255)
let batteryGreen = Color(red: 52/255, green: 199/255, blue: 89/255)

// MARK: - 1. Authentic Dynamic Island HUD (Borderless, Real System Drop Shadow)
struct CleanHUDView: View {
    var expanded: Bool
    var ancMode: Int = 0 // 0: NC, 1: Ambient, 2: Off

    var body: some View {
        VStack(spacing: 0) {
            if !expanded {
                // Compact Connected State
                HStack(spacing: 12) {
                    Image(nsImage: hpImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 1) {
                        Text("Sony WH-1000XM6")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(textPrimary)
                        Text("Connected • BGM Focus")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(textSecondary)
                    }

                    Spacer(minLength: 16)

                    HStack(spacing: 5) {
                        Image(systemName: "battery.100")
                            .foregroundColor(batteryGreen)
                            .font(.system(size: 12))
                        Text("100%")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(textPrimary)
                    }
                }
                .padding(.horizontal, 14)
                .frame(width: 320, height: 46)
                .background(
                    RoundedRectangle(cornerRadius: 23, style: .continuous)
                        .fill(surfaceElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 23, style: .continuous)
                        .strokeBorder(borderSubtle, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 14, x: 0, y: 7)
            } else {
                // Expanded Quick Controls Island
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Image(nsImage: hpImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 36, height: 36)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Sony WH-1000XM6")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(textPrimary)
                            Text("Listening Mode: BGM Focus • LDAC")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(textSecondary)
                        }

                        Spacer()

                        HStack(spacing: 5) {
                            Image(systemName: "battery.100")
                                .foregroundColor(batteryGreen)
                                .font(.system(size: 12))
                            Text("100%")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(textPrimary)
                        }
                    }

                    // 3-Way Mode Segmented Control
                    HStack(spacing: 6) {
                        cleanModeBtn("Noise Canceling", icon: "waveform.path.ecg", selected: ancMode == 0)
                        cleanModeBtn("Ambient Sound", icon: "ear", selected: ancMode == 1)
                        cleanModeBtn("Off", icon: "speaker.slash", selected: ancMode == 2)
                    }

                    HStack {
                        Text("Sony Hub")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(textTertiary)
                        Spacer()
                        Text("Open Settings →")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(appleBlue)
                    }
                    .padding(.top, 2)
                }
                .padding(14)
                .frame(width: 380)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(surfaceElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(borderSubtle, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.40), radius: 18, x: 0, y: 9)
            }
        }
        .padding(24)
        .background(Color.clear)
    }

    private func cleanModeBtn(_ title: String, icon: String, selected: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .medium))
            Text(title)
                .font(.system(size: 11.5, weight: selected ? .semibold : .regular))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 30)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(selected ? appleBlue : Color(white: 1.0, opacity: 0.06))
        )
        .foregroundColor(selected ? .white : textSecondary)
    }
}

// Combined side-by-side presentation of both HUD states
struct CleanHUDShowcase: View {
    var body: some View {
        HStack(alignment: .center, spacing: 28) {
            VStack(spacing: 8) {
                CleanHUDView(expanded: false)
                Text("Appears on connect")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(textTertiary)
            }

            VStack(spacing: 8) {
                CleanHUDView(expanded: true, ancMode: 0)
                Text("Expands on mouse hover")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(textTertiary)
            }
        }
        .padding(24)
        .background(Color(red: 16/255, green: 18/255, blue: 23/255))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(borderSubtle, lineWidth: 1))
    }
}

// MARK: - 2. Authentic Studio Equalizer Window
struct CleanEqualizerView: View {
    let bands: [(String, Double)] = [
        ("31", 3.0), ("63", 4.5), ("125", 2.0), ("250", 0.0), ("500", -1.0),
        ("1k", 0.5), ("2k", 2.0), ("4k", 3.5), ("8k", 1.5), ("16k", -0.5)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Equalizer")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(textPrimary)
                    Text("Hardware DSP • WH-1000XM6 (10-Band)")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(textSecondary)
                }
                Spacer()
                Text("BGM Focus")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(textPrimary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(Color(white: 1.0, opacity: 0.1))
                    .clipShape(Capsule())
            }

            // Curve visualizer
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(white: 0.0, opacity: 0.25))
                    .frame(height: 54)

                HStack(spacing: 0) {
                    ForEach(0..<bands.count, id: \.self) { i in
                        VStack {
                            Spacer()
                            RoundedRectangle(cornerRadius: 2)
                                .fill(appleBlue.opacity(0.85))
                                .frame(width: 6, height: CGFloat(27 + bands[i].1 * 2.6))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 10)
            }

            // Sliders
            HStack(spacing: 6) {
                ForEach(bands, id: \.0) { band in
                    VStack(spacing: 5) {
                        Text(String(format: "%+.0f", band.1))
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundColor(band.1 != 0 ? appleBlue : textTertiary)

                        ZStack(alignment: .bottom) {
                            Capsule()
                                .fill(Color(white: 1.0, opacity: 0.10))
                                .frame(width: 4, height: 70)
                            Capsule()
                                .fill(appleBlue)
                                .frame(width: 4, height: CGFloat(35 + band.1 * 3.2))
                            Circle()
                                .fill(Color.white)
                                .frame(width: 12, height: 12)
                                .shadow(radius: 2)
                                .offset(y: -CGFloat(35 + band.1 * 3.2) + 6)
                        }
                        .frame(height: 70)

                        Text(band.0)
                            .font(.system(size: 9.5, weight: .regular))
                            .foregroundColor(textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            // Preset Pills
            HStack(spacing: 6) {
                ForEach(["Flat", "Cinema", "BGM Focus", "Concert Hall", "Voice", "Custom"], id: \.self) { p in
                    let sel = p == "BGM Focus"
                    Text(p)
                        .font(.system(size: 11, weight: sel ? .semibold : .regular))
                        .foregroundColor(sel ? .white : textSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(sel ? appleBlue : Color(white: 1.0, opacity: 0.06))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
            }
        }
        .padding(18)
        .frame(width: 420)
        .background(surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(borderSubtle, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.35), radius: 16, x: 0, y: 8)
    }
}

// MARK: - 3. Clean Menu Bar Popover
struct CleanMenuBarView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Headphone status header
            HStack(spacing: 10) {
                Image(nsImage: hpImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 1) {
                    Text("WH-1000XM6")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(textPrimary)
                    HStack(spacing: 4) {
                        Circle().fill(batteryGreen).frame(width: 6, height: 6)
                        Text("Connected • 100%")
                            .font(.system(size: 11, weight: .regular))
                            .foregroundColor(textSecondary)
                    }
                }
                Spacer()
            }

            Divider().background(Color(white: 1.0, opacity: 0.08))

            // Noise Control
            VStack(alignment: .leading, spacing: 6) {
                Text("NOISE CONTROL")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(textTertiary)

                HStack(spacing: 6) {
                    menuBtn("Noise Canceling", icon: "waveform.path.ecg", active: true)
                    menuBtn("Ambient", icon: "ear", active: false)
                    menuBtn("Off", icon: "speaker.slash", active: false)
                }
            }

            Divider().background(Color(white: 1.0, opacity: 0.08))

            // Multipoint
            HStack {
                Text("Audio Routing")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(textSecondary)
                Spacer()
                Text("MacBook Pro")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(textPrimary)
            }

            Divider().background(Color(white: 1.0, opacity: 0.08))

            // Footer
            HStack {
                Text("Open Sony Hub")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(appleBlue)
                Spacer()
                Text("Quit")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(textTertiary)
            }
        }
        .padding(14)
        .frame(width: 290)
        .background(surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(borderSubtle, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.35), radius: 16, x: 0, y: 8)
    }

    private func menuBtn(_ title: String, icon: String, active: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(title).font(.system(size: 11, weight: active ? .semibold : .regular))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 28)
        .background(active ? appleBlue : Color(white: 1.0, opacity: 0.06))
        .foregroundColor(active ? .white : textSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// Side-by-side presentation of Equalizer and Menu Bar Popover
struct CleanStudioShowcase: View {
    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            CleanEqualizerView()
            CleanMenuBarView()
        }
        .padding(24)
        .background(Color(red: 16/255, green: 18/255, blue: 23/255))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(borderSubtle, lineWidth: 1))
    }
}

// MARK: - 4. Clean 1280x640 Social Preview (Hallmark-compliant, No neon glow, No card-in-card)
struct CleanSocialCard: View {
    var body: some View {
        ZStack {
            Color(red: 16/255, green: 18/255, blue: 23/255)

            HStack(spacing: 50) {
                // Left Column: Clean Typography & HUD
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Sony Hub")
                            .font(.system(size: 52, weight: .bold))
                            .foregroundColor(textPrimary)
                        Text("macOS companion for Sony headphones.\nMenu bar controls, 10-band EQ, and connection HUD.")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(textSecondary)
                            .lineSpacing(4)
                    }

                    // Authentic floating pill
                    HStack(spacing: 12) {
                        Image(nsImage: hpImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 30, height: 30)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Sony WH-1000XM6")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(textPrimary)
                            Text("Connected • 100% Battery")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(batteryGreen)
                        }

                        Spacer()

                        Text("BGM Focus")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(white: 1.0, opacity: 0.08))
                            .clipShape(Capsule())
                    }
                    .padding(14)
                    .frame(width: 360)
                    .background(surfaceElevated)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(borderSubtle, lineWidth: 1))

                    Text("WH-1000XM6 / XM5 / XM4 / LinkBuds • Swift & SwiftUI • Open Source")
                        .font(.system(size: 12.5, weight: .regular))
                        .foregroundColor(textTertiary)
                }
                .frame(maxWidth: 580)

                Spacer()

                // Right Column: Headphone Asset with natural shadow
                Image(nsImage: hpImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 400, height: 400)
                    .shadow(color: Color.black.opacity(0.45), radius: 24, x: 0, y: 12)
            }
            .padding(64)
        }
        .frame(width: 1280, height: 640)
    }
}

// MARK: - @main Entry Point
@main
struct CleanVisualRenderer {
    @MainActor
    static func main() {
        print("🎨 Generating clean, human, authentic visual assets...")

        // 1. Social Preview Card (1280x640)
        save(CleanSocialCard(), to: "docs/social-preview.png", scale: 1.0)

        // 2. HUD Showcase (side-by-side)
        save(CleanHUDShowcase(), to: "docs/feature-hud-notch.png", scale: 2.0)

        // 3. Studio Showcase (Equalizer & Menu Bar)
        save(CleanStudioShowcase(), to: "docs/feature-10band-eq.png", scale: 2.0)

        // 4. Frames for clean demo GIF
        for s in 0...3 {
            let exp = (s == 1 || s == 2)
            let anc = (s == 2) ? 1 : 0
            save(CleanHUDView(expanded: exp, ancMode: anc), to: "/tmp/clean_hud_\(s).png", scale: 2.0)
        }

        print("✨ All clean assets rendered successfully!")
    }

    @MainActor
    static func save<V: View>(_ view: V, to path: String, scale: CGFloat = 2.0) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let cgImage = renderer.cgImage else {
            print("❌ Error rendering \(path)")
            return
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        guard let data = rep.representation(using: .png, properties: [:]) else { return }
        try? data.write(to: URL(fileURLWithPath: path))
        print("✅ Saved \(path) (\(data.count) bytes)")
    }
}
