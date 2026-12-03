//
//  HeadphoneColorway.swift
//  SonyBridge
//

import SwiftUI
import AppKit

enum SonyHeadphoneModel: String, CaseIterable {
    case wh1000xm6 = "wh-1000xm6"
    case wh1000xm5 = "wh-1000xm5"
    case wh1000xm4c = "wh-1000xm4c"
    case wh1000xm4 = "wh-1000xm4"
    case wh1000xm3 = "wh-1000xm3"
    case wh1000xm2 = "wh-1000xm2"
    case whch730n = "wh-ch730n"
    case whch720n = "wh-ch720n"
    case whch530 = "wh-ch530"
    case whch520 = "wh-ch520"
    case whult900n = "wh-ult900n"
    case whxb910n = "wh-xb910n"
    case whxb900n = "wh-xb900n"
    case mdrxb950bt = "mdr-xb950bt"
    case wf1000xm6 = "wf-1000xm6"
    case wf1000xm5 = "wf-1000xm5"
    case wf1000xm4 = "wf-1000xm4"
    case linkbudsS = "linkbuds-s"
    case linkbudsOpen = "linkbuds-open"
    case linkbudsFit = "linkbuds-fit"
    case linkbudsClip = "linkbuds-clip"
    case linkbuds = "linkbuds"
    case wfc710n = "wf-c710n"
    case wfc700n = "wf-c700n"

    var assetPrefix: String { rawValue }

    var availableColors: [HeadphoneColorway] {
        switch self {
        case .wh1000xm6:
            return [.blue, .black, .silver, .pink, .sandstone, .oliveGray]
        case .wh1000xm5:
            return [.black, .silver, .blue, .pink]
        case .wh1000xm4c:
            return [.black, .silver, .lavender]
        case .wh1000xm4:
            return [.black, .silver, .blue]
        case .wh1000xm3:
            return [.black, .silver]
        case .wh1000xm2:
            return [.black, .gold]
        case .whch730n:
            return [.black, .blue, .white, .beige, .pink]
        case .whch720n:
            return [.black, .blue, .white, .pink]
        case .whch530:
            return [.black, .cobalt, .white, .coral, .mint, .pink]
        case .whch520:
            return [.black, .blue, .white, .cappuccino, .pink, .yellow]
        case .whult900n:
            return [.black, .forestGray, .white]
        case .whxb910n, .whxb900n:
            return [.black, .blue]
        case .mdrxb950bt:
            return [.black, .gray]
        case .wf1000xm6:
            return [.black, .silver]
        case .wf1000xm5:
            return [.black, .silver, .pink]
        case .wf1000xm4:
            return [.black, .silver]
        case .linkbudsS:
            return [.black, .white, .blue, .ecru]
        case .linkbudsOpen:
            return [.black, .white]
        case .linkbudsFit:
            return [.black, .white, .green, .pink]
        case .linkbudsClip:
            return [.black, .greige, .green, .lavender]
        case .linkbuds:
            return [.white, .gray]
        case .wfc710n:
            return [.black, .blue, .white, .pink]
        case .wfc700n:
            return [.black, .white, .lavender, .sageGreen]
        }
    }

    var defaultColor: HeadphoneColorway {
        switch self {
        case .wh1000xm6: return .blue
        case .linkbuds: return .white
        default: return .black
        }
    }

    /// Resolves a Bluetooth device name (e.g. "WH-1000XM6", "WF-1000XM5", "LinkBuds S")
    /// to its canonical model. Specific series and WF earbuds are matched before generic
    /// XM tokens so earbuds never fall back to headband renders.
    static func resolve(from deviceName: String) -> SonyHeadphoneModel? {
        let lower = deviceName.lowercased()
            .replacingOccurrences(of: "_", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !lower.isEmpty else { return nil }

        let patterns: [(SonyHeadphoneModel, [String])] = [
            (.wf1000xm6, ["wf-1000xm6", "wf1000xm6"]),
            (.wf1000xm5, ["wf-1000xm5", "wf1000xm5"]),
            (.wf1000xm4, ["wf-1000xm4", "wf1000xm4"]),
            (.wh1000xm4c, ["wh-1000xm4c", "wh1000xm4c"]),
            (.wh1000xm6, ["wh-1000xm6", "wh1000xm6", "1000xm6", "xm6"]),
            (.wh1000xm5, ["wh-1000xm5", "wh1000xm5", "1000xm5", "xm5"]),
            (.wh1000xm4, ["wh-1000xm4", "wh1000xm4", "1000xm4", "xm4"]),
            (.wh1000xm3, ["wh-1000xm3", "wh1000xm3", "1000xm3", "xm3"]),
            (.wh1000xm2, ["wh-1000xm2", "wh1000xm2", "1000xm2", "xm2"]),
            (.whch730n, ["wh-ch730n", "whch730n", "ch730"]),
            (.whch720n, ["wh-ch720n", "whch720n", "ch720"]),
            (.whch530, ["wh-ch530", "whch530", "ch530"]),
            (.whch520, ["wh-ch520", "whch520", "ch520"]),
            (.whult900n, ["wh-ult900n", "whult900n", "ult wear", "ultwear"]),
            (.whxb910n, ["wh-xb910n", "whxb910n", "xb910"]),
            (.whxb900n, ["wh-xb900n", "whxb900n", "xb900"]),
            (.mdrxb950bt, ["mdr-xb950", "xb950bt", "xb950b1", "xb950"]),
            (.linkbudsS, ["linkbuds s", "linkbuds-s", "wf-ls900", "wfls900"]),
            (.linkbudsOpen, ["linkbuds open", "linkbuds-open", "wf-l910", "wfl910"]),
            (.linkbudsFit, ["linkbuds fit", "linkbuds-fit", "wf-ls910", "wfls910"]),
            (.linkbudsClip, ["linkbuds clip", "linkbuds-clip", "wf-lc900", "wflc900"]),
            (.linkbuds, ["linkbuds", "wf-l900", "wfl900"]),
            (.wfc710n, ["wf-c710n", "wfc710n", "c710"]),
            (.wfc700n, ["wf-c700n", "wfc700n", "c700"]),
        ]

        for (model, tokens) in patterns {
            if tokens.contains(where: { lower.contains($0) }) {
                return model
            }
        }
        return nil
    }
}

enum HeadphoneColorway: String, CaseIterable, Identifiable {
    case black = "black"
    case silver = "silver"
    case white = "white"
    case blue = "blue"
    case cobalt = "cobalt"
    case pink = "pink"
    case coral = "coral"
    case sandstone = "sandstone"
    case oliveGray = "olive-gray"
    case forestGray = "forest-gray"
    case gold = "gold"
    case beige = "beige"
    case cappuccino = "cappuccino"
    case greige = "greige"
    case ecru = "ecru"
    case yellow = "yellow"
    case green = "green"
    case sageGreen = "sage-green"
    case mint = "mint"
    case lavender = "lavender"
    case gray = "gray"

    var id: String { rawValue }

    var displayName: String {
        displayName(for: nil)
    }

    func displayName(for model: SonyHeadphoneModel?) -> String {
        switch self {
        case .black: return "Black"
        case .silver:
            switch model {
            case .wh1000xm5, .wh1000xm4, .wf1000xm5, .wf1000xm4:
                return "Silver"
            default:
                return "Platinum Silver"
            }
        case .white:
            return model == .whult900n ? "Off-White" : "White"
        case .blue:
            switch model {
            case .wh1000xm6, .wh1000xm5, .wh1000xm4:
                return "Midnight Blue"
            case .linkbudsS:
                return "Earth Blue"
            case .wfc710n:
                return "Glass Blue"
            default:
                return "Blue"
            }
        case .cobalt: return "Cobalt"
        case .pink:
            switch model {
            case .wh1000xm6:
                return "Sand Pink"
            case .wh1000xm5, .wf1000xm5:
                return "Smoky Pink"
            default:
                return "Pink"
            }
        case .coral: return "Coral"
        case .sandstone: return "Sandstone"
        case .oliveGray: return "Olive Gray"
        case .forestGray: return "Forest Gray"
        case .gold: return "Champagne Gold"
        case .beige: return "Beige"
        case .cappuccino: return "Cappuccino"
        case .greige: return "Greige"
        case .ecru: return "Ecru"
        case .yellow: return "Butter Yellow"
        case .green: return "Green"
        case .sageGreen: return "Sage Green"
        case .mint: return "Mint"
        case .lavender: return "Lavender"
        case .gray: return "Gray"
        }
    }

    var swatchColor: Color {
        swatchColor(for: nil)
    }

    func swatchColor(for model: SonyHeadphoneModel?) -> Color {
        switch self {
        case .black: return Color(red: 33/255, green: 32/255, blue: 40/255)
        case .silver: return Color(red: 211/255, green: 204/255, blue: 193/255)
        case .white: return Color(red: 245/255, green: 245/255, blue: 247/255)
        case .blue:
            switch model {
            case .whch520:
                return Color(red: 51/255, green: 187/255, blue: 213/255)
            case .linkbudsS:
                return Color(red: 66/255, green: 118/255, blue: 175/255)
            case .whxb910n, .whxb900n, .whch720n, .whch730n:
                return Color(red: 52/255, green: 74/255, blue: 102/255)
            default:
                return Color(red: 64/255, green: 78/255, blue: 98/255)
            }
        case .cobalt: return Color(red: 80/255, green: 101/255, blue: 172/255)
        case .pink: return Color(red: 223/255, green: 192/255, blue: 200/255)
        case .coral: return Color(red: 216/255, green: 95/255, blue: 103/255)
        case .sandstone: return Color(red: 149/255, green: 138/255, blue: 129/255)
        case .oliveGray: return Color(red: 138/255, green: 150/255, blue: 126/255)
        case .forestGray: return Color(red: 94/255, green: 113/255, blue: 106/255)
        case .gold: return Color(red: 221/255, green: 177/255, blue: 120/255)
        case .beige: return Color(red: 188/255, green: 169/255, blue: 160/255)
        case .cappuccino: return Color(red: 219/255, green: 198/255, blue: 182/255)
        case .greige: return Color(red: 210/255, green: 203/255, blue: 192/255)
        case .ecru: return Color(red: 224/255, green: 208/255, blue: 182/255)
        case .yellow: return Color(red: 245/255, green: 236/255, blue: 160/255)
        case .green: return Color(red: 141/255, green: 160/255, blue: 153/255)
        case .sageGreen: return Color(red: 182/255, green: 212/255, blue: 138/255)
        case .mint: return Color(red: 171/255, green: 196/255, blue: 192/255)
        case .lavender: return Color(red: 174/255, green: 161/255, blue: 188/255)
        case .gray: return Color(red: 122/255, green: 122/255, blue: 125/255)
        }
    }

    static func availableColors(for deviceName: String) -> [HeadphoneColorway] {
        if let model = SonyHeadphoneModel.resolve(from: deviceName) {
            return model.availableColors
        }
        return [.black]
    }
}

final class HeadphoneColorwayManager: ObservableObject {
    static let shared = HeadphoneColorwayManager()

    func selectedColor(for deviceName: String) -> HeadphoneColorway {
        let model = SonyHeadphoneModel.resolve(from: deviceName)
        let allowed = model?.availableColors ?? [.black]
        let key = storageKey(for: deviceName)
        if let raw = UserDefaults.standard.string(forKey: key),
           let color = HeadphoneColorway(rawValue: raw),
           allowed.contains(color) {
            return color
        }
        return model?.defaultColor ?? .black
    }

    func setColor(_ color: HeadphoneColorway, for deviceName: String) {
        let key = storageKey(for: deviceName)
        UserDefaults.standard.set(color.rawValue, forKey: key)
        objectWillChange.send()
    }

    static func resolveImageName(for deviceName: String, color: HeadphoneColorway) -> String? {
        if let model = SonyHeadphoneModel.resolve(from: deviceName) {
            let candidate = "\(model.assetPrefix)-\(color.rawValue)"
            if NSImage(named: candidate) != nil { return candidate }
            let defaultCandidate = "\(model.assetPrefix)-\(model.defaultColor.rawValue)"
            if NSImage(named: defaultCandidate) != nil { return defaultCandidate }
            if NSImage(named: model.assetPrefix) != nil { return model.assetPrefix }
        }
        let direct = deviceName.lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "-")
        if !direct.isEmpty, NSImage(named: direct) != nil {
            return direct
        }
        return nil
    }

    private func storageKey(for deviceName: String) -> String {
        let normalized = deviceName.lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "_")
        return "SonyHub_Colorway_\(normalized)"
    }
}
