//
//  HeadphoneColorway.swift
//  Sony Hub
//

import SwiftUI
import AppKit

enum HeadphoneColorway: String, CaseIterable, Identifiable {
    case black = "black"
    case silver = "silver"
    case blue = "blue"
    case pink = "pink"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .black: return "Black"
        case .silver: return "Platinum Silver"
        case .blue: return "Midnight Blue"
        case .pink: return "Smoky Pink"
        }
    }

    var swatchColor: Color {
        switch self {
        case .black: return Color(red: 32/255, green: 34/255, blue: 38/255)
        case .silver: return Color(red: 218/255, green: 214/255, blue: 206/255)
        case .blue: return Color(red: 28/255, green: 42/255, blue: 68/255)
        case .pink: return Color(red: 204/255, green: 161/255, blue: 160/255)
        }
    }

    static func availableColors(for deviceName: String) -> [HeadphoneColorway] {
        let lower = deviceName.lowercased()
        if lower.contains("xm5") && !lower.contains("wf-") {
            return [.black, .silver, .blue, .pink]
        } else if lower.contains("xm6") {
            return [.blue, .black, .silver]
        } else if lower.contains("xm4") && !lower.contains("wf-") {
            return [.black, .silver, .blue]
        } else if lower.contains("wf-1000xm5") {
            return [.black, .silver]
        }
        return [.black, .silver]
    }
}

final class HeadphoneColorwayManager: ObservableObject {
    static let shared = HeadphoneColorwayManager()

    func selectedColor(for deviceName: String) -> HeadphoneColorway {
        let key = storageKey(for: deviceName)
        if let raw = UserDefaults.standard.string(forKey: key), let color = HeadphoneColorway(rawValue: raw) {
            return color
        }
        // Defaults: XM6 defaults to Midnight Blue; other models default to Black
        if deviceName.lowercased().contains("xm6") {
            return .blue
        }
        return .black
    }

    func setColor(_ color: HeadphoneColorway, for deviceName: String) {
        let key = storageKey(for: deviceName)
        UserDefaults.standard.set(color.rawValue, forKey: key)
        objectWillChange.send()
    }

    private func storageKey(for deviceName: String) -> String {
        let normalized = deviceName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: " ", with: "_")
        return "SonyHub_Colorway_\(normalized)"
    }
}
