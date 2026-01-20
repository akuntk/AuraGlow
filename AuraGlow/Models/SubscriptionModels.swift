//
//  SubscriptionModels.swift
//  AuraGlow
//
//  Data models for subscription management
//

import Foundation

// MARK: - Subscription Plan
struct SubscriptionPlan: Identifiable, Codable {
    let id: String
    let name: String
    let price: Decimal
    let currency: String
    let period: SubscriptionPeriod
    let trialDays: Int?
    let features: [String]

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: price as NSDecimalNumber) ?? "$\(price)"
    }

    var periodText: String {
        switch period {
        case .weekly:
            return "week"
        case .monthly:
            return "month"
        case .yearly:
            return "year"
        }
    }

    var hasFreeTrial: Bool {
        return (trialDays ?? 0) > 0
    }

    var trialText: String? {
        guard let days = trialDays, days > 0 else { return nil }
        return "\(days)-day free trial"
    }
}

// MARK: - Subscription Period
enum SubscriptionPeriod: String, Codable {
    case weekly
    case monthly
    case yearly

    var displayName: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        }
    }
}

// MARK: - Subscription Receipt
struct SubscriptionReceipt: Codable {
    let productId: String
    let purchaseDate: Date
    let expirationDate: Date
    let isTrialPeriod: Bool
    let originalTransactionId: String

    var isExpired: Bool {
        return expirationDate < Date()
    }

    var daysUntilExpiration: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: expirationDate)
        return max(0, components.day ?? 0)
    }

    var formattedExpirationDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: expirationDate)
    }
}

// MARK: - Entitlement
struct Entitlement: Identifiable, Codable {
    let id: String
    let productId: String
    let isActive: Bool
    let willRenew: Bool
    let expirationDate: Date?
    let purchasedDate: Date

    static let premium = Entitlement(
        id: "premium",
        productId: Constants.RevenueCat.weeklyProductId,
        isActive: false,
        willRenew: false,
        expirationDate: nil,
        purchasedDate: Date()
    )
}

// MARK: - Customer Info
struct CustomerInfo: Codable {
    let userId: String
    let entitlements: [String: Entitlement]
    let activeSubscriptions: [String]
    let firstSeen: Date
    let latestExpirationDate: Date?

    var isPremium: Bool {
        return entitlements["premium"]?.isActive ?? false
    }

    var hasActiveSubscription: Bool {
        return !activeSubscriptions.isEmpty
    }

    static let empty = CustomerInfo(
        userId: "",
        entitlements: [:],
        activeSubscriptions: [],
        firstSeen: Date(),
        latestExpirationDate: nil
    )
}

// MARK: - Purchase Event
enum PurchaseEvent {
    case started(productId: String)
    case completed(productId: String, transactionId: String)
    case failed(productId: String, error: Error)
    case cancelled(productId: String)
    case restored(count: Int)

    var analyticsName: String {
        switch self {
        case .started: return "purchase_started"
        case .completed: return "purchase_completed"
        case .failed: return "purchase_failed"
        case .cancelled: return "purchase_cancelled"
        case .restored: return "purchases_restored"
        }
    }
}

// MARK: - Default Plans
extension SubscriptionPlan {
    static let weeklyPlan = SubscriptionPlan(
        id: Constants.RevenueCat.weeklyProductId,
        name: "Weekly Premium",
        price: 6.99,
        currency: "USD",
        period: .weekly,
        trialDays: 3,
        features: [
            "Full color palette access",
            "Colors to avoid list",
            "Virtual color try-on",
            "Detailed aura reading",
            "Unlimited scans"
        ]
    )

    static let monthlyPlan = SubscriptionPlan(
        id: "auraglow_monthly_1999",
        name: "Monthly Premium",
        price: 19.99,
        currency: "USD",
        period: .monthly,
        trialDays: 7,
        features: [
            "All Weekly features",
            "Priority support",
            "Early access to new features"
        ]
    )

    static let yearlyPlan = SubscriptionPlan(
        id: "auraglow_yearly_4999",
        name: "Yearly Premium",
        price: 49.99,
        currency: "USD",
        period: .yearly,
        trialDays: 7,
        features: [
            "All Monthly features",
            "Best value (65% savings)",
            "Exclusive seasonal updates"
        ]
    )

    static let allPlans: [SubscriptionPlan] = [weeklyPlan, monthlyPlan, yearlyPlan]
}
