//
//  UserScan.swift
//  AuraGlow
//
//  User Scan Data Model
//

import SwiftUI
import UIKit

// MARK: - User Scan
struct UserScan: Identifiable, Codable {
    let id: UUID
    let imageData: Data
    let scanDate: Date
    var result: AnalysisResult?

    init(image: UIImage, result: AnalysisResult? = nil) {
        self.id = UUID()
        self.imageData = image.jpegData(compressionQuality: 0.8) ?? Data()
        self.scanDate = Date()
        self.result = result
    }

    var image: UIImage? {
        UIImage(data: imageData)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: scanDate)
    }
}

// MARK: - Analysis Result
struct AnalysisResult: Codable, Identifiable {
    let id: UUID
    let season: ColorSeason
    let undertone: Undertone
    let contrastLevel: ContrastLevel
    let confidence: Double
    let skinToneHex: String
    let auraDescription: String

    init(
        season: ColorSeason,
        undertone: Undertone,
        contrastLevel: ContrastLevel,
        confidence: Double,
        skinToneHex: String
    ) {
        self.id = UUID()
        self.season = season
        self.undertone = undertone
        self.contrastLevel = contrastLevel
        self.confidence = confidence
        self.skinToneHex = skinToneHex
        self.auraDescription = season.description
    }

    var confidencePercentage: String {
        "\(Int(confidence * 100))%"
    }
}

// MARK: - Detected Face Region
struct FaceRegion {
    let bounds: CGRect
    let leftEyePosition: CGPoint?
    let rightEyePosition: CGPoint?
    let mouthPosition: CGPoint?

    // Cheek sampling areas (avoiding eyes and mouth)
    var leftCheekRegion: CGRect {
        let cheekWidth = bounds.width * 0.2
        let cheekHeight = bounds.height * 0.15
        let x = bounds.minX + bounds.width * 0.1
        let y = bounds.midY + bounds.height * 0.05
        return CGRect(x: x, y: y, width: cheekWidth, height: cheekHeight)
    }

    var rightCheekRegion: CGRect {
        let cheekWidth = bounds.width * 0.2
        let cheekHeight = bounds.height * 0.15
        let x = bounds.maxX - bounds.width * 0.3
        let y = bounds.midY + bounds.height * 0.05
        return CGRect(x: x, y: y, width: cheekWidth, height: cheekHeight)
    }

    var foreheadRegion: CGRect {
        let foreheadWidth = bounds.width * 0.4
        let foreheadHeight = bounds.height * 0.12
        let x = bounds.midX - foreheadWidth / 2
        let y = bounds.minY + bounds.height * 0.1
        return CGRect(x: x, y: y, width: foreheadWidth, height: foreheadHeight)
    }
}
