//
//  Constants.swift
//  AuraGlow
//
//  App-wide constants and configuration
//

import Foundation
import SwiftUI

// MARK: - App Constants
enum Constants {

    // MARK: - App Info
    enum App {
        static let name = "AuraGlow"
        static let version = "1.0.0"
        static let minimumIOSVersion = "16.0"
    }

    // MARK: - Camera Settings
    enum Camera {
        static let minimumLuminosity: CGFloat = 0.3  // Minimum brightness threshold
        static let optimalLuminosity: CGFloat = 0.5  // Optimal brightness
        static let faceDetectionMinSize: CGFloat = 0.15  // Minimum face size (% of frame)
        static let captureQuality: CGFloat = 0.9  // JPEG compression quality
    }

    // MARK: - Analysis Settings
    enum Analysis {
        static let scanDuration: Double = 3.5  // Scanning animation duration
        static let confidenceThreshold: Double = 0.7  // Minimum confidence for results
    }

    // MARK: - UI Dimensions
    enum UI {
        static let cornerRadius: CGFloat = 20
        static let buttonHeight: CGFloat = 56
        static let iconSize: CGFloat = 24
        static let spacing: CGFloat = 16
        static let padding: CGFloat = 20

        // Face guide oval
        static let faceGuideWidthRatio: CGFloat = 0.7
        static let faceGuideHeightRatio: CGFloat = 0.5
    }

    // MARK: - Animation Durations
    enum Animation {
        static let quick: Double = 0.2
        static let standard: Double = 0.3
        static let slow: Double = 0.5
        static let scanning: Double = 3.5
    }

    // MARK: - Haptic Feedback
    enum Haptics {
        static let captureImpact: UIImpactFeedbackGenerator.FeedbackStyle = .medium
        static let successNotification: UINotificationFeedbackGenerator.FeedbackType = .success
        static let errorNotification: UINotificationFeedbackGenerator.FeedbackType = .error
    }

    // MARK: - RevenueCat
    enum RevenueCat {
        static let apiKey = "YOUR_REVENUECAT_API_KEY"  // Replace with actual key
        static let weeklyProductId = "auraglow_weekly_699"
        static let trialDays = 3
    }

    // MARK: - Copywriting (Gen Z Style)
    enum Copy {
        static let appTagline = "Discover Your Glow ✨"
        static let scanButtonTitle = "Reveal My Aura"
        static let analysisStarting = "Reading your vibe..."
        static let analysisSkinTone = "Scanning skin tone..."
        static let analysisEyeColor = "Analyzing eye color..."
        static let analysisCalculating = "Calculating your aura..."
        static let analysisComplete = "Aura Revealed ✨"
        static let unlockFullReport = "Unlock Your Full Glow"
        static let lightingWarning = "Move to brighter light ☀️"
        static let faceNotDetected = "Center your face in the frame"
        static let perfectLighting = "Perfect lighting! ✨"
    }

    // MARK: - UserDefaults Keys
    enum UserDefaultsKeys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let isPremiumUser = "isPremiumUser"
        static let scanHistory = "scanHistory"
    }
}
