//
//  ColorSeason.swift
//  AuraGlow
//
//  Four Seasons Color Analysis Model
//

import SwiftUI

// MARK: - Color Season Enum
enum ColorSeason: String, CaseIterable, Codable {
    case spring = "Spring"
    case summer = "Summer"
    case autumn = "Autumn"
    case winter = "Winter"

    // MARK: - Display Properties
    var displayName: String {
        rawValue
    }

    var emoji: String {
        switch self {
        case .spring: return "🌸"
        case .summer: return "☀️"
        case .autumn: return "🍂"
        case .winter: return "❄️"
        }
    }

    var description: String {
        switch self {
        case .spring:
            return "You radiate warmth and vitality! Your aura glows with fresh, bright energy like a blooming garden."
        case .summer:
            return "Cool and ethereal, your vibe is soft yet captivating. You embody graceful, muted elegance."
        case .autumn:
            return "Rich and grounded, your energy is warm and earthy. You bring depth and authenticity to every space."
        case .winter:
            return "Bold and striking, your presence commands attention. You carry an icy clarity that's undeniably magnetic."
        }
    }

    // MARK: - Color Palettes
    var primaryGradient: [Color] {
        switch self {
        case .spring:
            return [Color(hex: "FFB347"), Color(hex: "FFCC33"), Color(hex: "FF6B6B")]
        case .summer:
            return [Color(hex: "A8DADC"), Color(hex: "457B9D"), Color(hex: "E8B4BC")]
        case .autumn:
            return [Color(hex: "D4A373"), Color(hex: "BC6C25"), Color(hex: "606C38")]
        case .winter:
            return [Color(hex: "A855F7"), Color(hex: "3B82F6"), Color(hex: "EC4899")]
        }
    }

    var bestColors: [Color] {
        switch self {
        case .spring:
            return [
                Color(hex: "FF6B6B"), // Coral
                Color(hex: "FFD93D"), // Warm Yellow
                Color(hex: "6BCB77"), // Fresh Green
                Color(hex: "FF8C42"), // Peach Orange
                Color(hex: "4ECDC4"), // Turquoise
                Color(hex: "FFE66D")  // Light Gold
            ]
        case .summer:
            return [
                Color(hex: "E8B4BC"), // Dusty Rose
                Color(hex: "A8DADC"), // Soft Blue
                Color(hex: "B5838D"), // Mauve
                Color(hex: "C9CBA3"), // Sage
                Color(hex: "957FEF"), // Lavender
                Color(hex: "87CEEB")  // Sky Blue
            ]
        case .autumn:
            return [
                Color(hex: "BC6C25"), // Burnt Orange
                Color(hex: "606C38"), // Olive Green
                Color(hex: "9B2226"), // Deep Red
                Color(hex: "D4A373"), // Camel
                Color(hex: "BB9457"), // Mustard
                Color(hex: "6B4423")  // Chocolate
            ]
        case .winter:
            return [
                Color(hex: "1D3557"), // Navy
                Color(hex: "E63946"), // True Red
                Color(hex: "FFFFFF"), // Pure White
                Color(hex: "A855F7"), // Vivid Purple
                Color(hex: "000000"), // Black
                Color(hex: "3B82F6")  // Royal Blue
            ]
        }
    }

    var avoidColors: [Color] {
        switch self {
        case .spring:
            return [Color(hex: "1D3557"), Color(hex: "6C757D"), Color(hex: "000000")]
        case .summer:
            return [Color(hex: "FF6B6B"), Color(hex: "FF8C42"), Color(hex: "FFD93D")]
        case .autumn:
            return [Color(hex: "E8B4BC"), Color(hex: "A8DADC"), Color(hex: "FFFFFF")]
        case .winter:
            return [Color(hex: "D4A373"), Color(hex: "C9CBA3"), Color(hex: "FFE66D")]
        }
    }
}

// MARK: - Undertone
enum Undertone: String, Codable {
    case cool = "Cool"
    case warm = "Warm"
    case neutral = "Neutral"
}

// MARK: - Contrast Level
enum ContrastLevel: String, Codable {
    case high = "High"
    case low = "Low"
    case medium = "Medium"
}
