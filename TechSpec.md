# Technical Design Document (TDD)
## Project: AuraGlow iOS App

## 1. Tech Stack
-   **Language:** Swift 5+
-   **Framework:** SwiftUI (Lifecycle: SwiftUI App)
-   **Architecture:** MVVM (Model-View-ViewModel)
-   **Minimum iOS Version:** iOS 16.0
-   **Device Orientation:** Portrait only

## 2. Key Libraries & Dependencies
-   **RevenueCat (Purchases):** For handling subscriptions and paywalls.
-   **CoreImage / Vision Framework:** For face detection (CIDetector) and color extraction. No external heavy AI models for MVP to keep app size small and fast.
-   **SwiftUICharts (Optional):** For visualizing the color spectrum (if needed).

## 3. Project Structure
```text
AuraGlow/
├── App/
│   ├── AuraGlowApp.swift
│   └── DependencyContainer.swift
├── Models/
│   ├── UserScan.swift (Stores raw image & date)
│   ├── ColorSeason.swift (Enum: Spring, Summer, Autumn, Winter)
│   └── AnalysisResult.swift
├── ViewModels/
│   ├── CameraViewModel.swift (AVFoundation logic)
│   ├── AnalysisViewModel.swift (The core algo logic)
│   └── PaywallViewModel.swift (RevenueCat logic)
├── Views/
│   ├── Onboarding/
│   ├── Camera/
│   │   └── SmartCameraView.swift
│   ├── Analysis/
│   │   └── ScanningAnimationView.swift
│   ├── Results/
│   │   └── PaletteView.swift
│   └── Paywall/
│       └── PaywallView.swift
├── Services/
│   ├── ColorAnalyzerService.swift (The math: RGB -> LAB conversion)
│   └── PurchaseService.swift (RevenueCat wrapper)
└── Utils/
    ├── Extensions/ (Color+Hex, View+Glassmorphism)
    └── Constants.swift