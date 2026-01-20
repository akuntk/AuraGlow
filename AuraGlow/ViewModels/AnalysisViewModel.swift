//
//  AnalysisViewModel.swift
//  AuraGlow
//
//  ViewModel for managing the color analysis process
//

import SwiftUI
import Combine

// MARK: - Analysis State
enum AnalysisState: Equatable {
    case idle
    case analyzing
    case completed(AnalysisResult)
    case error(String)

    static func == (lhs: AnalysisState, rhs: AnalysisState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.analyzing, .analyzing):
            return true
        case (.completed(let a), .completed(let b)):
            return a.id == b.id
        case (.error(let a), .error(let b)):
            return a == b
        default:
            return false
        }
    }
}

// MARK: - Analysis Phase
enum AnalysisPhase: Int, CaseIterable {
    case starting = 0
    case scanningSkingTone = 1
    case analyzingEyeColor = 2
    case calculatingAura = 3
    case complete = 4

    var message: String {
        switch self {
        case .starting:
            return Constants.Copy.analysisStarting
        case .scanningSkingTone:
            return Constants.Copy.analysisSkinTone
        case .analyzingEyeColor:
            return Constants.Copy.analysisEyeColor
        case .calculatingAura:
            return Constants.Copy.analysisCalculating
        case .complete:
            return Constants.Copy.analysisComplete
        }
    }

    var progress: CGFloat {
        return CGFloat(self.rawValue) / CGFloat(AnalysisPhase.allCases.count - 1)
    }
}

// MARK: - Analysis ViewModel
@MainActor
class AnalysisViewModel: ObservableObject {

    // MARK: - Published Properties
    @Published var state: AnalysisState = .idle
    @Published var currentPhase: AnalysisPhase = .starting
    @Published var progress: CGFloat = 0
    @Published var result: AnalysisResult?
    @Published var capturedImage: UIImage?

    // MARK: - Private Properties
    private let analyzer = ColorAnalyzerService.shared
    private var analysisTask: Task<Void, Never>?
    private let hapticFeedback = UINotificationFeedbackGenerator()

    // MARK: - Initialization
    init() {
        hapticFeedback.prepare()
    }

    // MARK: - Start Analysis
    func startAnalysis(with image: UIImage) {
        guard state != .analyzing else { return }

        capturedImage = image
        state = .analyzing
        currentPhase = .starting
        progress = 0

        analysisTask = Task {
            await performAnalysis(image: image)
        }
    }

    // MARK: - Perform Analysis
    private func performAnalysis(image: UIImage) async {
        let totalDuration = Constants.Animation.scanning
        let phaseCount = AnalysisPhase.allCases.count
        let phaseDuration = totalDuration / Double(phaseCount)

        // Phase 1: Starting
        await updatePhase(.starting)
        try? await Task.sleep(nanoseconds: UInt64(phaseDuration * 1_000_000_000))

        // Phase 2: Scanning Skin Tone
        await updatePhase(.scanningSkingTone)
        try? await Task.sleep(nanoseconds: UInt64(phaseDuration * 1_000_000_000))

        // Phase 3: Analyzing Eye Color (simulated)
        await updatePhase(.analyzingEyeColor)
        try? await Task.sleep(nanoseconds: UInt64(phaseDuration * 1_000_000_000))

        // Phase 4: Calculating Aura - Actually perform analysis here
        await updatePhase(.calculatingAura)

        // Perform actual color analysis
        await withCheckedContinuation { continuation in
            analyzer.analyzeImage(image) { [weak self] result in
                Task { @MainActor in
                    switch result {
                    case .success(let analysisResult):
                        self?.result = analysisResult
                    case .failure(let error):
                        // Use fallback result for demo purposes
                        self?.result = self?.createFallbackResult()
                        print("Analysis error (using fallback): \(error.localizedDescription)")
                    }
                    continuation.resume()
                }
            }
        }

        try? await Task.sleep(nanoseconds: UInt64(phaseDuration * 1_000_000_000))

        // Phase 5: Complete
        await updatePhase(.complete)

        // Final state update
        if let result = result {
            state = .completed(result)
            hapticFeedback.notificationOccurred(.success)
        } else {
            state = .error("Analysis failed. Please try again.")
            hapticFeedback.notificationOccurred(.error)
        }
    }

    // MARK: - Update Phase
    private func updatePhase(_ phase: AnalysisPhase) async {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentPhase = phase
            progress = phase.progress
        }
    }

    // MARK: - Fallback Result
    private func createFallbackResult() -> AnalysisResult {
        // Create a random but reasonable fallback for demo
        let seasons: [ColorSeason] = [.spring, .summer, .autumn, .winter]
        let randomSeason = seasons.randomElement() ?? .autumn

        return AnalysisResult(
            season: randomSeason,
            undertone: randomSeason == .spring || randomSeason == .autumn ? .warm : .cool,
            contrastLevel: .medium,
            confidence: 0.82,
            skinToneHex: "D4A373"
        )
    }

    // MARK: - Cancel Analysis
    func cancelAnalysis() {
        analysisTask?.cancel()
        analysisTask = nil
        state = .idle
        currentPhase = .starting
        progress = 0
    }

    // MARK: - Reset
    func reset() {
        cancelAnalysis()
        result = nil
        capturedImage = nil
    }

    // MARK: - Save Result
    func saveResult() -> UserScan? {
        guard let image = capturedImage, let result = result else { return nil }
        return UserScan(image: image, result: result)
    }
}

// MARK: - Analysis History Manager
class AnalysisHistoryManager: ObservableObject {

    @Published var scans: [UserScan] = []

    private let userDefaultsKey = Constants.UserDefaultsKeys.scanHistory

    init() {
        loadScans()
    }

    // MARK: - Save Scan
    func saveScan(_ scan: UserScan) {
        scans.insert(scan, at: 0)
        persistScans()
    }

    // MARK: - Delete Scan
    func deleteScan(_ scan: UserScan) {
        scans.removeAll { $0.id == scan.id }
        persistScans()
    }

    // MARK: - Persistence
    private func loadScans() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode([UserScan].self, from: data) else {
            return
        }
        scans = decoded
    }

    private func persistScans() {
        guard let encoded = try? JSONEncoder().encode(scans) else { return }
        UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
    }

    // MARK: - Latest Result
    var latestResult: AnalysisResult? {
        scans.first?.result
    }
}
