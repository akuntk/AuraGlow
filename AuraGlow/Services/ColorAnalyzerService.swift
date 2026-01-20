//
//  ColorAnalyzerService.swift
//  AuraGlow
//
//  Core color analysis engine: RGB → LAB conversion and skin tone analysis
//

import UIKit
import CoreImage
import Vision

// MARK: - LAB Color Space
struct LABColor {
    let L: CGFloat  // Lightness (0-100)
    let a: CGFloat  // Green-Red (-128 to 127)
    let b: CGFloat  // Blue-Yellow (-128 to 127)

    /// Determines if the color has warm undertone (positive b = yellow)
    var isWarm: Bool {
        return b > 0
    }

    /// Determines if the color has cool undertone (positive a = pink/red)
    var isCool: Bool {
        return a > 5 && b < 10
    }

    /// Undertone classification
    var undertone: Undertone {
        if b > 10 {
            return .warm
        } else if a > 8 && b < 5 {
            return .cool
        } else {
            return .neutral
        }
    }
}

// MARK: - RGB Color
struct RGBColor {
    let r: CGFloat  // 0-255
    let g: CGFloat  // 0-255
    let b: CGFloat  // 0-255

    var normalized: (r: CGFloat, g: CGFloat, b: CGFloat) {
        return (r / 255.0, g / 255.0, b / 255.0)
    }

    var hex: String {
        return String(format: "%02X%02X%02X", Int(r), Int(g), Int(b))
    }

    var uiColor: UIColor {
        return UIColor(red: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: 1.0)
    }
}

// MARK: - Color Analyzer Service
class ColorAnalyzerService {

    static let shared = ColorAnalyzerService()

    private init() {}

    // MARK: - Main Analysis Entry Point
    func analyzeImage(_ image: UIImage, completion: @escaping (Result<AnalysisResult, AnalysisError>) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(.failure(.invalidImage))
            return
        }

        // Detect face first
        detectFace(in: cgImage) { [weak self] result in
            switch result {
            case .success(let faceObservation):
                self?.extractSkinTone(from: cgImage, faceObservation: faceObservation) { skinResult in
                    switch skinResult {
                    case .success(let skinColor):
                        let analysisResult = self?.classifySeason(from: skinColor)
                        if let result = analysisResult {
                            completion(.success(result))
                        } else {
                            completion(.failure(.analysisError))
                        }
                    case .failure(let error):
                        completion(.failure(error))
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    // MARK: - Face Detection
    private func detectFace(in image: CGImage, completion: @escaping (Result<VNFaceObservation, AnalysisError>) -> Void) {
        let request = VNDetectFaceLandmarksRequest { request, error in
            if let error = error {
                print("Face detection error: \(error)")
                completion(.failure(.faceNotDetected))
                return
            }

            guard let observations = request.results as? [VNFaceObservation],
                  let face = observations.first else {
                completion(.failure(.faceNotDetected))
                return
            }

            completion(.success(face))
        }

        let handler = VNImageRequestHandler(cgImage: image, options: [:])

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                completion(.failure(.faceNotDetected))
            }
        }
    }

    // MARK: - Skin Tone Extraction
    private func extractSkinTone(from image: CGImage, faceObservation: VNFaceObservation, completion: @escaping (Result<RGBColor, AnalysisError>) -> Void) {
        let imageWidth = CGFloat(image.width)
        let imageHeight = CGFloat(image.height)

        // Convert normalized face bounds to pixel coordinates
        let faceBounds = faceObservation.boundingBox
        let faceRect = CGRect(
            x: faceBounds.origin.x * imageWidth,
            y: (1 - faceBounds.origin.y - faceBounds.height) * imageHeight,
            width: faceBounds.width * imageWidth,
            height: faceBounds.height * imageHeight
        )

        // Define sampling regions (cheeks and forehead, avoiding eyes and mouth)
        let sampleRegions = calculateSampleRegions(faceRect: faceRect)

        // Extract average color from sample regions
        var totalR: CGFloat = 0
        var totalG: CGFloat = 0
        var totalB: CGFloat = 0
        var sampleCount: CGFloat = 0

        guard let context = createBitmapContext(for: image) else {
            completion(.failure(.analysisError))
            return
        }

        let data = context.data?.assumingMemoryBound(to: UInt8.self)
        let bytesPerRow = context.bytesPerRow

        for region in sampleRegions {
            let clampedRegion = clampRegion(region, to: CGSize(width: imageWidth, height: imageHeight))

            for y in stride(from: Int(clampedRegion.minY), to: Int(clampedRegion.maxY), by: 2) {
                for x in stride(from: Int(clampedRegion.minX), to: Int(clampedRegion.maxX), by: 2) {
                    let offset = y * bytesPerRow + x * 4

                    guard let data = data else { continue }

                    let r = CGFloat(data[offset])
                    let g = CGFloat(data[offset + 1])
                    let b = CGFloat(data[offset + 2])

                    // Filter out non-skin colors (basic skin tone range)
                    if isSkinTone(r: r, g: g, b: b) {
                        totalR += r
                        totalG += g
                        totalB += b
                        sampleCount += 1
                    }
                }
            }
        }

        guard sampleCount > 0 else {
            completion(.failure(.skinToneExtractionFailed))
            return
        }

        let avgColor = RGBColor(
            r: totalR / sampleCount,
            g: totalG / sampleCount,
            b: totalB / sampleCount
        )

        completion(.success(avgColor))
    }

    // MARK: - Sample Regions Calculation
    private func calculateSampleRegions(faceRect: CGRect) -> [CGRect] {
        // Left cheek region
        let leftCheek = CGRect(
            x: faceRect.minX + faceRect.width * 0.1,
            y: faceRect.minY + faceRect.height * 0.45,
            width: faceRect.width * 0.2,
            height: faceRect.height * 0.2
        )

        // Right cheek region
        let rightCheek = CGRect(
            x: faceRect.maxX - faceRect.width * 0.3,
            y: faceRect.minY + faceRect.height * 0.45,
            width: faceRect.width * 0.2,
            height: faceRect.height * 0.2
        )

        // Forehead region
        let forehead = CGRect(
            x: faceRect.midX - faceRect.width * 0.2,
            y: faceRect.minY + faceRect.height * 0.08,
            width: faceRect.width * 0.4,
            height: faceRect.height * 0.15
        )

        return [leftCheek, rightCheek, forehead]
    }

    // MARK: - Skin Tone Validation
    private func isSkinTone(r: CGFloat, g: CGFloat, b: CGFloat) -> Bool {
        // Basic skin tone detection heuristic
        // Skin typically has R > G > B pattern with specific ratios
        let isValidRange = r > 50 && g > 40 && b > 20
        let hasRedDominance = r > g && r > b
        let hasSkinRatio = (r - g) < 100 && (g - b) < 100
        let notTooSaturated = max(r, g, b) - min(r, g, b) < 150

        return isValidRange && hasRedDominance && hasSkinRatio && notTooSaturated
    }

    // MARK: - RGB to LAB Conversion
    func rgbToLAB(_ rgb: RGBColor) -> LABColor {
        // Step 1: RGB to XYZ
        let xyz = rgbToXYZ(rgb)

        // Step 2: XYZ to LAB
        return xyzToLAB(xyz)
    }

    private func rgbToXYZ(_ rgb: RGBColor) -> (x: CGFloat, y: CGFloat, z: CGFloat) {
        // Normalize and apply gamma correction
        func gammaCorrect(_ value: CGFloat) -> CGFloat {
            let v = value / 255.0
            return v > 0.04045 ? pow((v + 0.055) / 1.055, 2.4) : v / 12.92
        }

        let r = gammaCorrect(rgb.r)
        let g = gammaCorrect(rgb.g)
        let b = gammaCorrect(rgb.b)

        // Convert to XYZ using sRGB matrix
        let x = r * 0.4124564 + g * 0.3575761 + b * 0.1804375
        let y = r * 0.2126729 + g * 0.7151522 + b * 0.0721750
        let z = r * 0.0193339 + g * 0.1191920 + b * 0.9503041

        return (x * 100, y * 100, z * 100)
    }

    private func xyzToLAB(_ xyz: (x: CGFloat, y: CGFloat, z: CGFloat)) -> LABColor {
        // D65 illuminant reference values
        let refX: CGFloat = 95.047
        let refY: CGFloat = 100.000
        let refZ: CGFloat = 108.883

        func labTransform(_ t: CGFloat) -> CGFloat {
            let delta: CGFloat = 6.0 / 29.0
            return t > pow(delta, 3) ? pow(t, 1.0/3.0) : t / (3 * pow(delta, 2)) + 4.0/29.0
        }

        let fx = labTransform(xyz.x / refX)
        let fy = labTransform(xyz.y / refY)
        let fz = labTransform(xyz.z / refZ)

        let L = 116 * fy - 16
        let a = 500 * (fx - fy)
        let b = 200 * (fy - fz)

        return LABColor(L: L, a: a, b: b)
    }

    // MARK: - Season Classification
    func classifySeason(from skinColor: RGBColor) -> AnalysisResult {
        let lab = rgbToLAB(skinColor)

        // Determine undertone
        let undertone = lab.undertone

        // Determine contrast level based on lightness
        let contrastLevel: ContrastLevel
        if lab.L > 70 {
            contrastLevel = .low
        } else if lab.L < 45 {
            contrastLevel = .high
        } else {
            contrastLevel = .medium
        }

        // Classify season based on undertone and contrast
        let season: ColorSeason
        let confidence: Double

        switch (undertone, contrastLevel) {
        case (.warm, .high), (.warm, .medium):
            // Warm + High/Medium Contrast = Autumn
            season = .autumn
            confidence = calculateConfidence(lab: lab, targetSeason: .autumn)

        case (.warm, .low):
            // Warm + Low Contrast = Spring
            season = .spring
            confidence = calculateConfidence(lab: lab, targetSeason: .spring)

        case (.cool, .high), (.cool, .medium):
            // Cool + High/Medium Contrast = Winter
            season = .winter
            confidence = calculateConfidence(lab: lab, targetSeason: .winter)

        case (.cool, .low):
            // Cool + Low Contrast = Summer
            season = .summer
            confidence = calculateConfidence(lab: lab, targetSeason: .summer)

        case (.neutral, .high):
            // Neutral + High Contrast = Winter (tends toward bold)
            season = .winter
            confidence = calculateConfidence(lab: lab, targetSeason: .winter) * 0.9

        case (.neutral, .low):
            // Neutral + Low Contrast = Summer (tends toward soft)
            season = .summer
            confidence = calculateConfidence(lab: lab, targetSeason: .summer) * 0.9

        case (.neutral, .medium):
            // Neutral + Medium = Could be any, default to Autumn
            season = lab.b > 5 ? .autumn : .summer
            confidence = 0.75
        }

        return AnalysisResult(
            season: season,
            undertone: undertone,
            contrastLevel: contrastLevel,
            confidence: min(confidence, 0.95),
            skinToneHex: skinColor.hex
        )
    }

    // MARK: - Confidence Calculation
    private func calculateConfidence(lab: LABColor, targetSeason: ColorSeason) -> Double {
        // Base confidence
        var confidence: Double = 0.7

        switch targetSeason {
        case .spring:
            // Spring: Warm, light, clear
            if lab.b > 10 { confidence += 0.1 }
            if lab.L > 60 { confidence += 0.1 }
            if lab.a > 5 && lab.a < 20 { confidence += 0.05 }

        case .summer:
            // Summer: Cool, light, muted
            if lab.a > 5 && lab.b < 10 { confidence += 0.1 }
            if lab.L > 55 { confidence += 0.1 }

        case .autumn:
            // Autumn: Warm, deep, muted
            if lab.b > 15 { confidence += 0.1 }
            if lab.L < 60 { confidence += 0.1 }
            if lab.a > 10 { confidence += 0.05 }

        case .winter:
            // Winter: Cool, high contrast, clear
            if lab.a > 8 && lab.b < 8 { confidence += 0.1 }
            if lab.L < 50 || lab.L > 75 { confidence += 0.1 }
        }

        return confidence
    }

    // MARK: - Helper Methods
    private func createBitmapContext(for image: CGImage) -> CGContext? {
        let width = image.width
        let height = image.height
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8

        let colorSpace = CGColorSpaceCreateDeviceRGB()

        return CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: bitsPerComponent,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ).map { context in
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return context
        }
    }

    private func clampRegion(_ region: CGRect, to size: CGSize) -> CGRect {
        return CGRect(
            x: max(0, region.minX),
            y: max(0, region.minY),
            width: min(region.width, size.width - region.minX),
            height: min(region.height, size.height - region.minY)
        )
    }
}

// MARK: - Analysis Errors
enum AnalysisError: Error, LocalizedError {
    case invalidImage
    case faceNotDetected
    case skinToneExtractionFailed
    case analysisError

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Unable to process the image"
        case .faceNotDetected:
            return "No face detected in the image"
        case .skinToneExtractionFailed:
            return "Could not extract skin tone from the image"
        case .analysisError:
            return "Analysis failed. Please try again"
        }
    }
}
