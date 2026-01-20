//
//  Color+Extensions.swift
//  AuraGlow
//
//  Color utilities and hex conversion
//

import SwiftUI

// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    func toHex() -> String? {
        guard let components = UIColor(self).cgColor.components else { return nil }
        let r = components[0]
        let g = components.count > 1 ? components[1] : r
        let b = components.count > 2 ? components[2] : r
        return String(format: "%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}

// MARK: - AuraGlow Theme Colors
extension Color {
    static let auraBackground = Color(hex: "0D0D1A")
    static let auraPrimary = Color(hex: "A855F7")
    static let auraSecondary = Color(hex: "EC4899")
    static let auraAccent = Color(hex: "3B82F6")
    static let auraNeon = Color(hex: "00FF88")
    static let auraGold = Color(hex: "FFD700")

    static let auraGradientStart = Color(hex: "A855F7")
    static let auraGradientMiddle = Color(hex: "EC4899")
    static let auraGradientEnd = Color(hex: "3B82F6")
}

// MARK: - Gradient Presets
extension LinearGradient {
    static let auraGlow = LinearGradient(
        colors: [.auraGradientStart, .auraGradientMiddle, .auraGradientEnd],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let auraNeon = LinearGradient(
        colors: [Color(hex: "00FF88"), Color(hex: "00D4FF")],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let auraFire = LinearGradient(
        colors: [Color(hex: "FF6B6B"), Color(hex: "FFE66D")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let auraDark = LinearGradient(
        colors: [Color.black, Color(hex: "0D0D1A"), Color(hex: "1A0D2E")],
        startPoint: .top,
        endPoint: .bottom
    )
}
