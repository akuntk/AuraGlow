//
//  PurchaseService.swift
//  AuraGlow
//
//  RevenueCat integration for subscription management
//

import Foundation
import StoreKit

// MARK: - Purchase Error
enum PurchaseError: Error, LocalizedError {
    case productNotFound
    case purchaseFailed(String)
    case restoreFailed(String)
    case notEntitled
    case networkError
    case userCancelled

    var errorDescription: String? {
        switch self {
        case .productNotFound:
            return "Product not found. Please try again later."
        case .purchaseFailed(let message):
            return "Purchase failed: \(message)"
        case .restoreFailed(let message):
            return "Restore failed: \(message)"
        case .notEntitled:
            return "You don't have an active subscription."
        case .networkError:
            return "Network error. Please check your connection."
        case .userCancelled:
            return "Purchase was cancelled."
        }
    }
}

// MARK: - Subscription Status
enum SubscriptionStatus: Equatable {
    case notSubscribed
    case trial(expiresAt: Date)
    case subscribed(expiresAt: Date)
    case expired

    var isActive: Bool {
        switch self {
        case .trial, .subscribed:
            return true
        case .notSubscribed, .expired:
            return false
        }
    }

    var statusText: String {
        switch self {
        case .notSubscribed:
            return "Free"
        case .trial(let date):
            let days = Calendar.current.dateComponents([.day], from: Date(), to: date).day ?? 0
            return "Trial (\(days) days left)"
        case .subscribed:
            return "Premium ✨"
        case .expired:
            return "Expired"
        }
    }
}

// MARK: - Product Info
struct ProductInfo: Identifiable {
    let id: String
    let displayName: String
    let displayPrice: String
    let description: String
    let hasFreeTrial: Bool
    let trialDuration: String?

    static let weeklyDefault = ProductInfo(
        id: Constants.RevenueCat.weeklyProductId,
        displayName: "Weekly Premium",
        displayPrice: "$6.99",
        description: "Full access to all features",
        hasFreeTrial: true,
        trialDuration: "3 days"
    )
}

// MARK: - Purchase Service
@MainActor
class PurchaseService: ObservableObject {

    // MARK: - Singleton
    static let shared = PurchaseService()

    // MARK: - Published Properties
    @Published var subscriptionStatus: SubscriptionStatus = .notSubscribed
    @Published var availableProducts: [ProductInfo] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Private Properties
    private var purchasedProductIDs: Set<String> = []
    private var productsLoaded = false

    // StoreKit 2
    private var updateListenerTask: Task<Void, Error>?

    // MARK: - Initialization
    private init() {
        // Start listening for transactions
        updateListenerTask = listenForTransactions()

        // Load initial status
        Task {
            await loadSubscriptionStatus()
            await loadProducts()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Configure (Call on app launch)
    func configure() {
        // RevenueCat configuration would go here
        // Purchases.configure(withAPIKey: Constants.RevenueCat.apiKey)
        print("🛒 PurchaseService configured")
    }

    // MARK: - Load Products
    func loadProducts() async {
        guard !productsLoaded else { return }

        isLoading = true
        errorMessage = nil

        do {
            // Using StoreKit 2
            let productIDs = [Constants.RevenueCat.weeklyProductId]
            let products = try await Product.products(for: productIDs)

            availableProducts = products.map { product in
                ProductInfo(
                    id: product.id,
                    displayName: product.displayName,
                    displayPrice: product.displayPrice,
                    description: product.description,
                    hasFreeTrial: product.subscription?.introductoryOffer != nil,
                    trialDuration: formatTrialDuration(product.subscription?.introductoryOffer)
                )
            }

            // If no products found from StoreKit, use defaults for development
            if availableProducts.isEmpty {
                availableProducts = [.weeklyDefault]
            }

            productsLoaded = true
        } catch {
            print("❌ Failed to load products: \(error)")
            // Use default product for development
            availableProducts = [.weeklyDefault]
            errorMessage = "Unable to load products. Using default pricing."
        }

        isLoading = false
    }

    // MARK: - Purchase
    func purchase(productID: String) async throws {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        // Get product
        guard let product = try await Product.products(for: [productID]).first else {
            throw PurchaseError.productNotFound
        }

        // Attempt purchase
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            // Check verification
            switch verification {
            case .verified(let transaction):
                // Successful purchase
                await transaction.finish()
                await loadSubscriptionStatus()
                print("✅ Purchase successful: \(transaction.productID)")

            case .unverified(_, let error):
                throw PurchaseError.purchaseFailed(error.localizedDescription)
            }

        case .userCancelled:
            throw PurchaseError.userCancelled

        case .pending:
            // Transaction is pending (e.g., parental approval)
            print("⏳ Purchase pending approval")

        @unknown default:
            throw PurchaseError.purchaseFailed("Unknown purchase result")
        }
    }

    // MARK: - Restore Purchases
    func restorePurchases() async throws {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        // Sync with App Store
        try await AppStore.sync()

        // Reload subscription status
        await loadSubscriptionStatus()

        if !subscriptionStatus.isActive {
            throw PurchaseError.notEntitled
        }

        print("✅ Purchases restored successfully")
    }

    // MARK: - Load Subscription Status
    func loadSubscriptionStatus() async {
        // Check for active subscriptions
        for await result in Transaction.currentEntitlements {
            switch result {
            case .verified(let transaction):
                if transaction.productID == Constants.RevenueCat.weeklyProductId {
                    // Check if it's a trial or regular subscription
                    if let expirationDate = transaction.expirationDate {
                        if transaction.offerType == .introductory {
                            subscriptionStatus = .trial(expiresAt: expirationDate)
                        } else {
                            subscriptionStatus = .subscribed(expiresAt: expirationDate)
                        }
                    }
                    purchasedProductIDs.insert(transaction.productID)
                    return
                }
            case .unverified:
                continue
            }
        }

        // No active subscription found
        subscriptionStatus = .notSubscribed
    }

    // MARK: - Check Premium Access
    var isPremium: Bool {
        subscriptionStatus.isActive
    }

    func checkPremiumAccess() async -> Bool {
        await loadSubscriptionStatus()
        return isPremium
    }

    // MARK: - Transaction Listener
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                switch result {
                case .verified(let transaction):
                    await transaction.finish()
                    await self.loadSubscriptionStatus()
                case .unverified:
                    break
                }
            }
        }
    }

    // MARK: - Helper Methods
    private func formatTrialDuration(_ offer: Product.SubscriptionOffer?) -> String? {
        guard let offer = offer else { return nil }

        let value = offer.period.value
        switch offer.period.unit {
        case .day:
            return "\(value) day\(value > 1 ? "s" : "")"
        case .week:
            return "\(value) week\(value > 1 ? "s" : "")"
        case .month:
            return "\(value) month\(value > 1 ? "s" : "")"
        case .year:
            return "\(value) year\(value > 1 ? "s" : "")"
        @unknown default:
            return nil
        }
    }
}

// MARK: - Mock Purchase Service (For Development/Preview)
@MainActor
class MockPurchaseService: ObservableObject {
    @Published var subscriptionStatus: SubscriptionStatus = .notSubscribed
    @Published var isLoading: Bool = false

    func simulatePurchase() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        subscriptionStatus = .trial(expiresAt: Date().addingTimeInterval(3 * 24 * 60 * 60))
        isLoading = false
    }

    func simulateExpire() {
        subscriptionStatus = .expired
    }

    func reset() {
        subscriptionStatus = .notSubscribed
    }
}
