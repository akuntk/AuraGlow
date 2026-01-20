//
//  PaywallView.swift
//  AuraGlow
//
//  Premium subscription paywall with RevenueCat integration
//

import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PaywallViewModel()
    @State private var animateFeatures = false

    private let features: [PremiumFeature] = [
        .fullColorPalette,
        .avoidColors,
        .virtualTryOn,
        .detailedAuraReading
    ]

    var body: some View {
        ZStack {
            // Background
            LinearGradient.auraDark
                .ignoresSafeArea()

            // Animated background particles
            ParticleEffectView()
                .opacity(0.5)

            // Content
            contentView

            // Success overlay
            if viewModel.showSuccessAnimation {
                successOverlay
            }
        }
        .onChange(of: viewModel.state) { newState in
            if case .success = newState {
                // Auto dismiss after success
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    dismiss()
                }
            }
        }
    }

    // MARK: - Content View
    private var contentView: some View {
        VStack(spacing: 0) {
            // Close button
            HStack {
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white.opacity(0.7))
                        .frame(width: 32, height: 32)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    // Header
                    headerSection

                    // Features
                    featuresSection

                    // Pricing Card
                    pricingCard

                    // CTA Button
                    ctaButton

                    // Terms
                    termsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 15) {
            // Glow icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.auraPrimary.opacity(0.6), .clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 80
                        )
                    )
                    .frame(width: 150, height: 150)
                    .blur(radius: 20)

                Image(systemName: "crown.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(LinearGradient.auraGlow)
            }

            Text("Unlock Your Full Glow")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            Text("Get unlimited access to all premium features")
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Features Section
    private var featuresSection: some View {
        VStack(spacing: 15) {
            ForEach(Array(features.enumerated()), id: \.element) { index, feature in
                FeatureRowView(feature: feature)
                    .offset(x: animateFeatures ? 0 : -50)
                    .opacity(animateFeatures ? 1 : 0)
                    .animation(
                        .spring(response: 0.6, dampingFraction: 0.8)
                        .delay(Double(index) * 0.1),
                        value: animateFeatures
                    )
            }
        }
        .onAppear {
            animateFeatures = true
        }
    }

    // MARK: - Pricing Card
    private var pricingCard: some View {
        VStack(spacing: 15) {
            // Trial badge
            if viewModel.currentProduct?.hasFreeTrial == true {
                HStack(spacing: 6) {
                    Image(systemName: "gift.fill")
                    Text("\(viewModel.currentProduct?.trialDuration?.uppercased() ?? "3-DAY") FREE TRIAL")
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.auraNeon)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.auraNeon.opacity(0.15))
                .cornerRadius(20)
            }

            // Price
            HStack(alignment: .bottom, spacing: 5) {
                Text(viewModel.currentProduct?.displayPrice ?? "$6.99")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("/week")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.bottom, 10)
            }

            // Price breakdown
            Text("after free trial • cancel anytime")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.vertical, 25)
        .frame(maxWidth: .infinity)
        .glassmorphism()
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [.auraPrimary.opacity(0.8), .auraSecondary.opacity(0.5)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
    }

    // MARK: - CTA Button
    private var ctaButton: some View {
        Button(action: { viewModel.purchase() }) {
            ZStack {
                if viewModel.state == .purchasing || viewModel.state == .loading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    HStack(spacing: 10) {
                        Text("Start Free Trial")
                            .font(.system(size: 18, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                ZStack {
                    LinearGradient.auraGlow

                    // Shimmer effect
                    ShimmerView()
                }
            )
            .cornerRadius(30)
            .shadow(color: .auraPrimary.opacity(0.5), radius: 20, y: 10)
        }
        .disabled(viewModel.state == .purchasing || viewModel.state == .loading)
        .opacity(viewModel.state == .purchasing ? 0.7 : 1.0)

        // Error message
        if case .error(let message) = viewModel.state {
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(.red)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
        }
    }

    // MARK: - Terms Section
    private var termsSection: some View {
        VStack(spacing: 10) {
            HStack(spacing: 20) {
                Button("Restore Purchases") {
                    viewModel.restorePurchases()
                }
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))

                Text("•")
                    .foregroundColor(.white.opacity(0.3))

                Button("Terms") {
                    openURL("https://yourapp.com/terms")
                }
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))

                Text("•")
                    .foregroundColor(.white.opacity(0.3))

                Button("Privacy") {
                    openURL("https://yourapp.com/privacy")
                }
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
            }

            Text("Subscription automatically renews unless canceled at least 24 hours before the end of the current period. Payment will be charged to your Apple ID account.")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.4))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
    }

    // MARK: - Success Overlay
    private var successOverlay: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            VStack(spacing: 30) {
                // Success animation
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.auraNeon.opacity(0.6), .clear],
                                center: .center,
                                startRadius: 20,
                                endRadius: 100
                            )
                        )
                        .frame(width: 200, height: 200)
                        .blur(radius: 30)

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.auraNeon)
                        .shadow(color: .auraNeon.opacity(0.8), radius: 20)
                }

                Text("Welcome to Premium! ✨")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("Your full glow has been unlocked")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .transition(.opacity)
    }

    // MARK: - Helper Methods
    private func openURL(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
    }
}

// MARK: - Feature Row View
struct FeatureRowView: View {
    let feature: PremiumFeature

    var body: some View {
        HStack(spacing: 15) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.auraPrimary.opacity(0.3), .auraSecondary.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)

                Image(systemName: feature.icon)
                    .font(.system(size: 22))
                    .foregroundStyle(LinearGradient.auraGlow)
            }

            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(feature.rawValue)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                Text(feature.description)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            // Check
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(.auraNeon)
        }
        .padding()
        .glassmorphism(cornerRadius: 16)
    }
}

// MARK: - Shimmer View
struct ShimmerView: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            LinearGradient(
                colors: [
                    .clear,
                    .white.opacity(0.2),
                    .clear
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geometry.size.width * 2)
            .offset(x: -geometry.size.width + (geometry.size.width * 2 * phase))
            .onAppear {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
        }
        .clipped()
    }
}

// MARK: - Preview
#Preview {
    PaywallView()
}
