import AppKit
import SwiftUI

// MARK: - Asset Loader
let hpPath = "Client/macos/Assets.xcassets/wh-1000xm6.imageset/wh-1000xm6.png"
let hpImage = NSImage(contentsOfFile: hpPath) ?? NSImage()

// MARK: - Design Tokens
let bgObsidian = Color(red: 10/255, green: 13/255, blue: 20/255)
let cardBg = Color(red: 17/255, green: 23/255, blue: 37/255)
let cardInner = Color(red: 23/255, green: 31/255, blue: 48/255)
let cardStroke = Color(white: 1.0, opacity: 0.12)
let cardStrokeActive = Color(red: 59/255, green: 130/255, blue: 246/255, opacity: 0.8)
let accentBlue = Color(red: 59/255, green: 130/255, blue: 246/255)
let accentCyan = Color(red: 56/255, green: 189/255, blue: 248/255)
let greenBattery = Color(red: 52/255, green: 211/255, blue: 153/255)
let textWhite = Color.white
let textMuted = Color(red: 156/255, green: 163/255, blue: 175/255)
let textSubtle = Color(red: 107/255, green: 114/255, blue: 128/255)

// MARK: - Helper Views
struct DeviceBezel<Content: View>: View {
    var title: String = ""
    let content: Content

    init(title: String = "", @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            // Window Header Bar
            HStack(spacing: 8) {
                Circle().fill(Color(red: 239/255, green: 68/255, blue: 68/255)).frame(width: 10, height: 10)
                Circle().fill(Color(red: 245/255, green: 158/255, blue: 11/255)).frame(width: 10, height: 10)
                Circle().fill(Color(red: 16/255, green: 185/255, blue: 129/255)).frame(width: 10, height: 10)
                Spacer()
                if !title.isEmpty {
                    Text(title)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(textMuted)
                }
                Spacer()
                Color.clear.frame(width: 40, height: 10)
            }
            .padding(.horizontal, 14)
            .frame(height: 30)
            .background(Color(red: 14/255, green: 18/255, blue: 28/255))

            content
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(cardStroke, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.55), radius: 18, x: 0, y: 10)
    }
}

// MARK: - 1. Dynamic Island & Notch HUD Showcase
struct HUDShowcaseView: View {
    var body: some View {
        ZStack {
            bgObsidian

            VStack(spacing: 28) {
                // Section Title & Badge
                VStack(spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundColor(accentCyan)
                        Text("AIRPODS-STYLE DYNAMIC ISLAND HUD")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(accentCyan)
                    }
                    Text("Animated Connection Pill & Quick-Control Island")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    Text("Slides smoothly from the MacBook notch when headphones power on. Hover to reveal instant controls.")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(textMuted)
                }

                // MacBook Top Bezel with Notch and Side-by-Side HUD States
                HStack(spacing: 32) {
                    // State A: Compact Connected Pill
                    VStack(alignment: .leading, spacing: 10) {
                        Text("1. ON CONNECT (GLANCEABLE)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(accentBlue)

                        VStack(spacing: 0) {
                            // Notch Bar
                            ZStack(alignment: .top) {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color(red: 16/255, green: 20/255, blue: 30/255))
                                    .frame(width: 420, height: 32)
                                    .overlay(
                                        HStack {
                                            Text("  Finder  File  Edit")
                                                .font(.system(size: 11))
                                                .foregroundColor(textSubtle)
                                                .padding(.leading, 12)
                                            Spacer()
                                            HStack(spacing: 8) {
                                                Image(systemName: "headphones")
                                                Image(systemName: "battery.100").foregroundColor(greenBattery)
                                                Text("100%")
                                            }
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundColor(textMuted)
                                            .padding(.trailing, 12)
                                        }
                                    )
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(Color.black)
                                    .frame(width: 130, height: 22)
                            }

                            // Compact Drop-down Pill
                            HStack(spacing: 10) {
                                Image(nsImage: hpImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 26, height: 26)

                                VStack(alignment: .leading, spacing: 1) {
                                    Text("Sony WH-1000XM6")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("Connected • BGM Focus")
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundColor(accentCyan)
                                }

                                Spacer()

                                HStack(spacing: 4) {
                                    Image(systemName: "battery.100")
                                        .foregroundColor(greenBattery)
                                        .font(.system(size: 11))
                                    Text("100%")
                                        .font(.system(size: 11, weight: .heavy))
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(.horizontal, 14)
                            .frame(width: 310, height: 42)
                            .background(
                                RoundedRectangle(cornerRadius: 21, style: .continuous)
                                    .fill(Color(red: 12/255, green: 15/255, blue: 24/255))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 21, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.6), radius: 12, x: 0, y: 6)
                            .padding(.top, 2)
                        }
                        .frame(width: 420, height: 110)
                        .background(Color(red: 8/255, green: 10/255, blue: 16/255))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(cardStroke, lineWidth: 1)
                        )
                    }

                    // State B: Hover-Expanded Quick Controls
                    VStack(alignment: .leading, spacing: 10) {
                        Text("2. ON HOVER (QUICK CONTROLS)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(accentBlue)

                        VStack(spacing: 0) {
                            // Notch Bar
                            ZStack(alignment: .top) {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color(red: 16/255, green: 20/255, blue: 30/255))
                                    .frame(width: 420, height: 32)
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(Color.black)
                                    .frame(width: 130, height: 22)
                            }

                            // Expanded Island Card
                            VStack(spacing: 10) {
                                HStack(spacing: 10) {
                                    Image(nsImage: hpImage)
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: 34, height: 34)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Sony WH-1000XM6")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                        HStack(spacing: 5) {
                                            Text("Mode: BGM Focus")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(accentCyan)
                                            Text("•").foregroundColor(textSubtle)
                                            Text("LDAC 990 kbps")
                                                .font(.system(size: 10, weight: .regular))
                                                .foregroundColor(textMuted)
                                        }
                                    }

                                    Spacer()

                                    HStack(spacing: 4) {
                                        Image(systemName: "battery.100")
                                            .foregroundColor(greenBattery)
                                        Text("100%")
                                            .font(.system(size: 12, weight: .heavy))
                                            .foregroundColor(.white)
                                    }
                                }

                                // 3-Way Toggles
                                HStack(spacing: 6) {
                                    hudBtn("Noise Canceling", icon: "waveform.path.ecg", active: true)
                                    hudBtn("Ambient Sound", icon: "ear", active: false)
                                    hudBtn("Off", icon: "speaker.slash", active: false)
                                }
                            }
                            .padding(12)
                            .frame(width: 380)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color(red: 12/255, green: 16/255, blue: 26/255))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.65), radius: 14, x: 0, y: 7)
                            .padding(.top, 2)
                        }
                        .frame(width: 420, height: 165)
                        .background(Color(red: 8/255, green: 10/255, blue: 16/255))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(cardStroke, lineWidth: 1)
                        )
                    }
                }
            }
            .padding(32)
        }
        .frame(width: 920, height: 320)
    }

    private func hudBtn(_ title: String, icon: String, active: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10, weight: .semibold))
            Text(title).font(.system(size: 11, weight: .semibold))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 30)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(active ? accentBlue : Color(white: 1.0, opacity: 0.08))
        )
        .foregroundColor(active ? .white : textMuted)
    }
}

// MARK: - 2. Studio 10-Band EQ Showcase
struct EQShowcaseView: View {
    let bands: [(String, Double)] = [
        ("31Hz", 3.0), ("63Hz", 4.5), ("125Hz", 2.0), ("250Hz", 0.0), ("500Hz", -1.0),
        ("1kHz", 0.5), ("2kHz", 2.0), ("4kHz", 3.5), ("8kHz", 1.5), ("16kHz", -0.5)
    ]

    var body: some View {
        ZStack {
            bgObsidian

            VStack(spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("STUDIO HARDWARE DSP EQUALIZER")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundColor(accentBlue)
                            Text("WH-1000XM6 NATIVE")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(accentCyan)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(accentCyan.opacity(0.15))
                                .clipShape(Capsule())
                        }
                        Text("Direct 10-Band Frequency Modulation & Clear Bass")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        Text("Active Preset:")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(textMuted)
                        Text("BGM Focus")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(accentBlue)
                            .clipShape(Capsule())
                    }
                }

                // Hardware Rack Card
                DeviceBezel(title: "XM6 Hub — Equalizer Console") {
                    VStack(spacing: 18) {
                        // Curve Visualizer Display
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(red: 10/255, green: 14/255, blue: 22/255))
                                .frame(height: 70)

                            // Grid lines
                            HStack {
                                ForEach(0..<10, id: \.self) { _ in
                                    Rectangle().fill(Color.white.opacity(0.04)).frame(width: 1)
                                    Spacer()
                                }
                            }
                            .padding(.horizontal, 24)

                            // Bar Spectrum
                            HStack(spacing: 0) {
                                ForEach(0..<bands.count, id: \.self) { i in
                                    VStack {
                                        Spacer()
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(
                                                LinearGradient(
                                                    colors: [accentCyan, accentBlue],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                )
                                            )
                                            .frame(width: 10, height: CGFloat(35 + bands[i].1 * 3.5))
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .padding(.horizontal, 18)
                        }

                        // 10 Sliders
                        HStack(spacing: 12) {
                            ForEach(bands, id: \.0) { band in
                                VStack(spacing: 6) {
                                    Text(String(format: "%+.1f", band.1))
                                        .font(.system(size: 10, weight: .heavy))
                                        .foregroundColor(band.1 != 0 ? accentCyan : textMuted)

                                    ZStack(alignment: .bottom) {
                                        Capsule()
                                            .fill(Color(white: 1.0, opacity: 0.12))
                                            .frame(width: 5, height: 95)
                                        Capsule()
                                            .fill(accentBlue)
                                            .frame(width: 5, height: CGFloat(47.5 + band.1 * 4.2))
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 16, height: 16)
                                            .shadow(color: Color.black.opacity(0.5), radius: 3, x: 0, y: 1)
                                            .offset(y: -CGFloat(47.5 + band.1 * 4.2) + 8)
                                    }
                                    .frame(height: 95)

                                    Text(band.0)
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(textMuted)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }

                        // Preset Selector Strip
                        HStack(spacing: 8) {
                            ForEach(["Flat", "Cinema", "BGM Focus", "Concert Hall", "Voice", "Bass Boost", "Excited", "Warm"], id: \.self) { p in
                                let sel = p == "BGM Focus"
                                Text(p)
                                    .font(.system(size: 11, weight: sel ? .heavy : .medium))
                                    .foregroundColor(sel ? .white : textMuted)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(sel ? accentBlue : Color(white: 1.0, opacity: 0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            }
                            Spacer()
                            Label("Save Custom", systemImage: "plus.circle")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(accentCyan)
                        }
                    }
                    .padding(20)
                    .background(cardBg)
                }
            }
            .padding(28)
        }
        .frame(width: 920, height: 420)
    }
}

// MARK: - 3. Listening Modes & Sound Staging Showcase
struct ModesShowcaseView: View {
    let modes: [(String, String, String, String, Color)] = [
        ("BGM Focus", "fatigue-free cafe curve", "Gentle -3dB roll-off at 8k/16k to eliminate ear fatigue for hours of coding and deep work.", "brain.head.profile", accentBlue),
        ("Cinema 360", "spatial acoustic stage", "360-degree spatial width, sub-bass rumble (+4.5dB at 31Hz), and boosted dialogue clarity.", "film", Color(red: 245/255, green: 158/255, blue: 11/255)),
        ("Concert Hall", "reverberant acoustics", "Expanded hall reverberation with dynamic presence and airy treble shimmer.", "music.note.house", Color(red: 236/255, green: 72/255, blue: 153/255)),
        ("Voice & Speech", "vocal presence boost", "High-clarity vocal lift with sub-bass cut for crystal clear Google Meet / Zoom calls and podcasts.", "waveform", Color(red: 16/255, green: 185/255, blue: 129/255)),
        ("Standard", "studio reference", "Uncolored, flat reference stereo balance matching Sony audio engineers' master tuning.", "tuningfork", textMuted)
    ]

    var body: some View {
        ZStack {
            bgObsidian

            VStack(spacing: 20) {
                VStack(spacing: 6) {
                    HStack(spacing: 8) {
                        Text("ACOUSTIC STAGING & DSP PRESETS")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(accentCyan)
                    }
                    Text("5 Dedicated Spatial Listening Modes")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    Text("Tuned hardware curves optimized for coding focus, 360 cinema immersion, and voice meetings.")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(textMuted)
                }

                HStack(spacing: 14) {
                    ForEach(modes, id: \.0) { m in
                        let isBgm = m.0 == "BGM Focus"
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: m.3)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(m.4)
                                    .frame(width: 32, height: 32)
                                    .background(m.4.opacity(0.18))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                Spacer()
                                if isBgm {
                                    Text("DEFAULT")
                                        .font(.system(size: 9, weight: .heavy))
                                        .foregroundColor(accentCyan)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(accentCyan.opacity(0.2))
                                        .clipShape(Capsule())
                                }
                            }

                            VStack(alignment: .leading, spacing: 3) {
                                Text(m.0)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                Text(m.1.uppercased())
                                    .font(.system(size: 9, weight: .heavy))
                                    .foregroundColor(m.4)
                            }

                            Text(m.2)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(textMuted)
                                .lineLimit(4)
                                .fixedSize(horizontal: false, vertical: true)

                            Spacer()
                        }
                        .padding(14)
                        .frame(width: 164, height: 180)
                        .background(cardBg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(isBgm ? accentBlue : cardStroke, lineWidth: isBgm ? 1.5 : 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(28)
        }
        .frame(width: 920, height: 310)
    }
}

// MARK: - 4. Polite Mobile Coexistence Showcase
struct CoexistenceShowcaseView: View {
    var body: some View {
        ZStack {
            bgObsidian

            VStack(spacing: 22) {
                VStack(spacing: 6) {
                    HStack(spacing: 8) {
                        Text("SMART MULTIPOINT & RFCOMM ARBITRATION")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(greenBattery)
                    }
                    Text("Polite Coexistence with Sony Sound Connect")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    Text("Sony headphones accept only 1 Bluetooth command channel. XM6 Hub detects your phone and yields politely.")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(textMuted)
                }

                HStack(spacing: 24) {
                    // Left: MacBook Pro Device Frame
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "laptopcomputer")
                                .foregroundColor(accentBlue)
                            Text("MacBook Pro (XM6 Hub)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                        }

                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "hand.raised.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(accentBlue)
                                Text("Yielded RFCOMM Channel")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("IDLE")
                                    .font(.system(size: 10, weight: .heavy))
                                    .foregroundColor(textSubtle)
                            }
                            Text("Detected Sony Sound Connect opening on phone. Released socket without disconnecting Bluetooth audio.")
                                .font(.system(size: 11))
                                .foregroundColor(textMuted)

                            Button(action: {}) {
                                HStack {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                    Text("Reconnect Controls to Mac")
                                }
                                .font(.system(size: 11, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .frame(height: 28)
                                .background(Color(white: 1.0, opacity: 0.1))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                            }
                        }
                        .padding(14)
                        .background(cardInner)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(16)
                    .frame(width: 340)
                    .background(cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(cardStroke, lineWidth: 1))

                    // Middle: Headset Multipoint Hub
                    VStack(spacing: 8) {
                        Image(nsImage: hpImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 64, height: 64)
                        Text("WH-1000XM6")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundColor(.white)
                        Text("Single-Socket RFCOMM")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(accentCyan)
                        HStack(spacing: 4) {
                            Circle().fill(greenBattery).frame(width: 6, height: 6)
                            Text("Zero Collisions")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(greenBattery)
                        }
                    }
                    .frame(width: 140)

                    // Right: iPhone Device Frame
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "iphone")
                                .foregroundColor(greenBattery)
                            Text("iPhone (Sound Connect)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                        }

                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(greenBattery)
                                Text("Connected Seamlessly")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("ACTIVE")
                                    .font(.system(size: 10, weight: .heavy))
                                    .foregroundColor(greenBattery)
                            }
                            Text("Official Sony app opens instantly. Never encounters 'Unable to connect: check device power' errors.")
                                .font(.system(size: 11))
                                .foregroundColor(textMuted)

                            HStack {
                                Image(systemName: "lock.shield.fill")
                                    .foregroundColor(greenBattery)
                                    .font(.system(size: 11))
                                Text("No restart required")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(textWhite)
                            }
                        }
                        .padding(14)
                        .background(cardInner)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(16)
                    .frame(width: 340)
                    .background(cardBg)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(cardStroke, lineWidth: 1))
                }
            }
            .padding(28)
        }
        .frame(width: 920, height: 320)
    }
}

// MARK: - 5. Menu Bar & Quick Controls Showcase
struct MenuBarShowcaseView: View {
    var body: some View {
        ZStack {
            bgObsidian

            VStack(spacing: 20) {
                VStack(spacing: 6) {
                    HStack(spacing: 8) {
                        Text("SYSTEM INTEGRATION")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(accentBlue)
                    }
                    Text("Menu Bar Quick Controls & ⌥ Shortcuts")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                    Text("Instant control without cluttering your desktop. ⌥ + Click toggles ANC system-wide.")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(textMuted)
                }

                HStack(spacing: 36) {
                    // Left: Menu Bar Strip
                    VStack(alignment: .leading, spacing: 14) {
                        Text("1. macOS MENU BAR STRIP")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(accentBlue)

                        HStack(spacing: 12) {
                            Text("  Finder  File  Edit  Window")
                                .font(.system(size: 13))
                                .foregroundColor(textSubtle)
                            Spacer()
                            HStack(spacing: 10) {
                                HStack(spacing: 4) {
                                    Image(systemName: "headphones")
                                    Text("XM6")
                                    Image(systemName: "battery.100").foregroundColor(greenBattery)
                                    Text("100%")
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 6))

                                Image(systemName: "wifi")
                                Image(systemName: "magnifyingglass")
                                Text("Tue 12:20 PM")
                            }
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                        }
                        .padding(.horizontal, 16)
                        .frame(width: 440, height: 38)
                        .background(Color(red: 16/255, green: 20/255, blue: 30/255))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(cardStroke, lineWidth: 1))

                        // Hotkey Callout
                        HStack(spacing: 10) {
                            Text("⌥ Option + Click")
                                .font(.system(size: 12, weight: .heavy))
                                .foregroundColor(accentCyan)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(accentCyan.opacity(0.18))
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                            Text("Instantly cycles: Noise Canceling → Ambient → Off")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(textMuted)
                        }
                    }

                    // Right: Quick Controls Popover
                    VStack(alignment: .leading, spacing: 14) {
                        Text("2. CLICK POPOVER")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(accentBlue)

                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 10) {
                                Image(nsImage: hpImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 36, height: 36)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("Sony WH-1000XM6")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("Connected • 100% 🔋")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundColor(greenBattery)
                                }
                                Spacer()
                                Text("Settings")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(accentBlue)
                            }

                            Divider().background(Color.white.opacity(0.1))

                            HStack(spacing: 6) {
                                qBtn("Noise Canceling", icon: "waveform.path.ecg", sel: true)
                                qBtn("Ambient", icon: "ear", sel: false)
                                qBtn("Off", icon: "speaker.slash", sel: false)
                            }
                        }
                        .padding(14)
                        .frame(width: 340)
                        .background(cardBg)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(cardStroke, lineWidth: 1))
                    }
                }
            }
            .padding(28)
        }
        .frame(width: 920, height: 280)
    }

    private func qBtn(_ title: String, icon: String, sel: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(title).font(.system(size: 11, weight: .bold))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 28)
        .background(sel ? accentBlue : Color(white: 1.0, opacity: 0.08))
        .foregroundColor(sel ? .white : textMuted)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

// MARK: - @main Entry Point
@main
struct RenderAllShowcases {
    @MainActor
    static func main() {
        print("🎨 Generating Apple-grade device mockups & feature diagrams...")

        // 1. Dynamic Island HUD
        save(HUDShowcaseView(), to: "docs/feature-hud-notch.png", scale: 2.0)

        // 2. Studio 10-Band EQ
        save(EQShowcaseView(), to: "docs/feature-10band-eq.png", scale: 2.0)

        // 3. Listening Modes
        save(ModesShowcaseView(), to: "docs/feature-listening-modes.png", scale: 2.0)

        // 4. Polite Coexistence
        save(CoexistenceShowcaseView(), to: "docs/feature-polite-coexistence.png", scale: 2.0)

        // 5. Menu Bar Quick Controls
        save(MenuBarShowcaseView(), to: "docs/feature-menubar-quickcontrols.png", scale: 2.0)

        // 6. Animated Demo Frames
        for s in 0...5 {
            save(GIFFrameView(stage: s), to: "/tmp/hud_anim_\(s).png", scale: 2.0)
        }

        print("✨ All 5 Apple-grade feature showcases rendered successfully!")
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

// MARK: - Animated GIF Frame Generator
struct GIFFrameView: View {
    var stage: Int // 0: Idle, 1: Drop, 2: Compact, 3: Expanded NC, 4: Expanded Ambient, 5: Expanded Off

    var body: some View {
        ZStack(alignment: .top) {
            bgObsidian

            VStack(spacing: 0) {
                // Notch Bar
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(red: 16/255, green: 20/255, blue: 30/255))
                        .frame(width: 540, height: 36)
                        .overlay(
                            HStack {
                                Text("  Finder  File  Edit")
                                    .font(.system(size: 12))
                                    .foregroundColor(textSubtle)
                                    .padding(.leading, 14)
                                Spacer()
                                HStack(spacing: 8) {
                                    Image(systemName: "headphones")
                                    if stage >= 2 {
                                        Image(systemName: "battery.100").foregroundColor(greenBattery)
                                        Text("100%")
                                    }
                                    Text("Tue 12:20 PM")
                                }
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(textMuted)
                                .padding(.trailing, 14)
                            }
                        )
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(Color.black)
                        .frame(width: 150, height: 26)
                }

                // Island States
                if stage == 1 {
                    // In transit
                    HStack(spacing: 8) {
                        Image(nsImage: hpImage).resizable().frame(width: 20, height: 20)
                        Text("Connecting...")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 180, height: 32)
                    .background(Color(red: 12/255, green: 15/255, blue: 24/255))
                    .clipShape(Capsule())
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.15), lineWidth: 1))
                    .padding(.top, 1)
                } else if stage == 2 {
                    // Compact Connected
                    HStack(spacing: 12) {
                        Image(nsImage: hpImage).resizable().frame(width: 26, height: 26)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Sony WH-1000XM6")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                            Text("Connected • BGM Focus")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(accentCyan)
                        }
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "battery.100").foregroundColor(greenBattery).font(.system(size: 11))
                            Text("100%").font(.system(size: 11, weight: .heavy)).foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 14)
                    .frame(width: 320, height: 42)
                    .background(RoundedRectangle(cornerRadius: 21, style: .continuous).fill(Color(red: 12/255, green: 15/255, blue: 24/255)))
                    .overlay(RoundedRectangle(cornerRadius: 21, style: .continuous).strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.6), radius: 14, x: 0, y: 7)
                    .padding(.top, 2)
                } else if stage >= 3 {
                    // Expanded Hover
                    let anc = stage == 3 ? 0 : (stage == 4 ? 1 : 2)
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            Image(nsImage: hpImage).resizable().frame(width: 34, height: 34)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Sony WH-1000XM6").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                                HStack(spacing: 5) {
                                    Text("Mode: BGM Focus").font(.system(size: 10, weight: .bold)).foregroundColor(accentCyan)
                                    Text("•").foregroundColor(textSubtle)
                                    Text("LDAC 990 kbps").font(.system(size: 10)).foregroundColor(textMuted)
                                }
                            }
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "battery.100").foregroundColor(greenBattery)
                                Text("100%").font(.system(size: 12, weight: .heavy)).foregroundColor(.white)
                            }
                        }

                        HStack(spacing: 6) {
                            gBtn("Noise Canceling", icon: "waveform.path.ecg", sel: anc == 0)
                            gBtn("Ambient Sound", icon: "ear", sel: anc == 1)
                            gBtn("Off", icon: "speaker.slash", sel: anc == 2)
                        }
                    }
                    .padding(12)
                    .frame(width: 380)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(red: 12/255, green: 16/255, blue: 26/255)))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.7), radius: 16, x: 0, y: 8)
                    .padding(.top, 2)
                }
            }
            .padding(.top, 10)
        }
        .frame(width: 580, height: 180)
    }

    private func gBtn(_ title: String, icon: String, sel: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10, weight: .semibold))
            Text(title).font(.system(size: 11, weight: .bold))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 30)
        .background(RoundedRectangle(cornerRadius: 7).fill(sel ? accentBlue : Color(white: 1.0, opacity: 0.08)))
        .foregroundColor(sel ? .white : textMuted)
    }
}
