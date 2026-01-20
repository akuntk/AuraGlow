//
//  PaywallViewModel.swift
//  AuraGlow
//
//  ViewModel for paywall and subscription management
//

import SwiftUI
import Combine

// MARK: - Paywall State
enum PaywallState: Equatable {
    case loading
    case ready
    case purchasing
    case success
    case error(String)
}

// MARK: - Paywall ViewModel
@MainActor
class PaywallViewModel: ObservableObject {

    // MARK: - Published Properties
    @Published var state: PaywallState = .loading
    @Published var products: [ProductInfo] = []
    @Published var selectedProductID: String?
    @Published var showSuccessAnimation: Bool = false

    // MARK: - Dependencies
    private let purchaseService = PurchaseService.shared
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var currentProduct: ProductInfo? {
        products.first { $0.id == selectedProductID } ?? products.first
    }

    var isPremium: Bool {
        purchaseService.subscriptionStatus.isActive
    }

    var subscriptionStatusText: String {
        purchaseService.subscriptionStatus.statusText
    }

    // MARK: - Initialization
    init() {
        setupBindings()
        loadProducts()
    }

    // MARK: - Setup Bindings
    private func setupBindings() {
        purchaseService.$availableProducts
            .receive(on: DispatchQueue.main)
            .sink { [weak self] products in
                self?.products = products
                self?.selectedProductID = products.first?.id
                if !products.isEmpty {
                    self?.state = .ready
                }
            }
            .store(in: &cancellables)

        purchaseService.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading && self?.state != .purchasing {
                    self?.state = .loading
                }
            }
            .store(in: &cancellables)

        purchaseService.$errorMessage
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.state = .error(error)
            }
            .store(in: &cancellables)
    }

    // MARK: - Load Products
    func loadProducts() {
        state = .loading
        Task {
            await purchaseService.loadProducts()
        }
    }

    // MARK: - Purchase
    func purchase() {
        guard let productID = selectedProductID ?? products.first?.id else {
            state = .error("No product selected")
            return
        }

        state = .purchasing

        Task {
            do {
                try await purchaseService.purchase(productID: productID)
                await handlePurchaseSuccess()
            } catch let error as PurchaseError {
                handlePurchaseError(error)
            } catch {
                handlePurchaseError(.purchaseFailed(error.localizedDescription))
            }
        }
    }

    // MARK: - Restore Purchases
    func restorePurchases() {
        state = .purchasing

        Task {
            do {
                try await purchaseService.restorePurchases()
                await handlePurchaseSuccess()
            } catch let error as PurchaseError {
                handlePurchaseError(error)
            } catch {
                handlePurchaseError(.restoreFailed(error.localizedDescription))
            }
        }
    }

    // MARK: - Handle Success
    private func handlePurchaseSuccess() async {
        // Haptic feedback
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.success)

        // Show success state
        state = .success
        showSuccessAnimation = true

        // Wait for animation
        try? await Task.sleep(nanoseconds: 2_000_000_000)

        showSuccessAnimation = false
    }

    // MARK: - Handle Error
    private func handlePurchaseError(_ error: PurchaseError) {
        // Haptic feedback
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.error)

        // Don't show error for user cancellation
        if case .userCancelled = error {
            state = .ready
            return
        }

        state = .error(error.localizedDescription ?? "Purchase failed")

        // Reset to ready after delay
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if case .error = state {
                state = .ready
            }
        }
    }

    // MARK: - Select Product
    func selectProduct(_ productID: String) {
        selectedProductID = productID

        // Haptic feedback
        let feedback = UIImpactFeedbackGenerator(style: .light)
        feedback.impactOccurred()
    }
}

// MARK: - Premium Feature Gate
struct PremiumFeatureGate {
    static func checkAccess(for feature: PremiumFeature) -> Bool {
        return PurchaseService.shared.isPremium
    }

    static func requiresPremium(_ feature: PremiumFeature) -> Bool {
        return feature.requiresPremium
    }
}

// MARK: - Premium Features
enum PremiumFeature: String, CaseIterable {
    case fullColorPalette = "Full Color Palette"
    case avoidColors = "Colors to Avoid"
    case virtualTryOn = "Virtual Try-On"
    case unlimitedScans = "Unlimited Scans"
    case detailedAuraReading = "Detailed Aura Reading"
    case exportResults = "Export Results"

    var requiresPremium: Bool {
        switch self {
        case .fullColorPalette, .avoidColors, .virtualTryOn, .detailedAuraReading, .exportResults:
            return true
        case .unlimitedScans:
            // First scan is free
            return false
        }
    }

    var icon: String {
        switch self {
        case .fullColorPalette: return "paintpalette.fill"
        case .avoidColors: return "xmark.circle.fill"
        case .virtualTryOn: return "wand.and.stars"
        case .unlimitedScans: return "arrow.triangle.2.circlepath"
        case .detailedAuraReading: return "sparkles"
        case .exportResults: return "square.and.arrow.up"
        }
    }

    var description: String {
        switch self {
        case .fullColorPalette:
            return "Access all your best colors"
        case .avoidColors:
            return "Know which colors to skip"
        case .virtualTryOn:
            return "See colors on your photo"
        case .unlimitedScans:
            return "Analyze anytime, anywhere"
        case .detailedAuraReading:
            return "Deep personality insights"
        case .exportResults:
            return "Share your color profile"
        }
    }
}
