//
//  ResultsView.swift
//  AuraGlow
//
//  Premium results display with color palettes and aura description
//

import SwiftUI

struct ResultsView: View {
    let result: AnalysisResult
    let capturedImage: UIImage?
    let onDismiss: () -> Void

    @State private var showPaywall = false
    @State private var animateIn = false
    @State private var selectedColorIndex: Int?

    var body: some View {
        ZStack {
            // Background
            LinearGradient.auraDark
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 30) {
                    // Header
                    headerSection

                    // Season Result Card
                    seasonResultCard
                        .offset(y: animateIn ? 0 : 50)
                        .opacity(animateIn ? 1 : 0)

                    // Best Colors Section
                    bestColorsSection
                        .offset(y: animateIn ? 0 : 50)
                        .opacity(animateIn ? 1 : 0)

                    // Avoid Colors Section (Locked for free users)
                    avoidColorsSection
                        .offset(y: animateIn ? 0 : 50)
                        .opacity(animateIn ? 1 : 0)

                    // Aura Description
                    auraDescriptionCard
                        .offset(y: animateIn ? 0 : 50)
                        .opacity(animateIn ? 1 : 0)

                    // Virtual Try-On Teaser
                    virtualTryOnTeaser
                        .offset(y: animateIn ? 0 : 50)
                        .opacity(animateIn ? 1 : 0)

                    // Action Buttons
                    actionButtons
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2)) {
                animateIn = true
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }

            Spacer()

            Text("Your Aura")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Spacer()

            Button(action: { /* Share */ }) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
        }
    }

    // MARK: - Season Result Card
    private var seasonResultCard: some View {
        GlassCard {
            VStack(spacing: 20) {
                // User photo with season badge
                ZStack {
                    if let image = capturedImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: result.season.primaryGradient,
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 3
                                    )
                            )
                    }

                    // Season badge
                    SeasonBadge(season: result.season, size: 50)
                        .offset(x: 40, y: 35)
                }

                // Season name
                VStack(spacing: 8) {
                    Text("You are a")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))

                    Text("\(result.season.emoji) \(result.season.displayName)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: result.season.primaryGradient,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    // Confidence
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.auraNeon)
                        Text("\(result.confidencePercentage) Match")
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .font(.system(size: 14, weight: .medium))
                }

                // Undertone & Contrast
                HStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("Undertone")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        Text(result.undertone.rawValue)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Rectangle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 1, height: 30)

                    VStack(spacing: 4) {
                        Text("Contrast")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        Text(result.contrastLevel.rawValue)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(.top, 10)
            }
        }
    }

    // MARK: - Best Colors Section
    private var bestColorsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("✨ Your Best Colors")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)

                Spacer()

                Text("FREE")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.auraNeon)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.auraNeon.opacity(0.2))
                    .cornerRadius(10)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(Array(result.season.bestColors.prefix(3).enumerated()), id: \.offset) { index, color in
                        ColorSwatchLarge(
                            color: color,
                            isSelected: selectedColorIndex == index
                        )
                        .onTapGesture {
                            withAnimation(.spring()) {
                                selectedColorIndex = selectedColorIndex == index ? nil : index
                            }
                        }
                    }

                    // Locked colors
                    ForEach(3..<6, id: \.self) { index in
                        ColorSwatchLarge(
                            color: result.season.bestColors[index],
                            isLocked: true
                        )
                        .onTapGesture {
                            showPaywall = true
                        }
                    }
                }
                .padding(.horizontal, 5)
            }
        }
    }

    // MARK: - Avoid Colors Section
    private var avoidColorsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("🚫 Colors to Avoid")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)

                Spacer()

                Image(systemName: "lock.fill")
                    .foregroundColor(.auraGold)
                Text("PRO")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.auraGold)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(0..<3, id: \.self) { index in
                        ColorSwatchLarge(
                            color: result.season.avoidColors[index],
                            isLocked: true
                        )
                        .onTapGesture {
                            showPaywall = true
                        }
                    }
                }
                .padding(.horizontal, 5)
            }
        }
        .padding()
        .glassmorphism()
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.auraGold.opacity(0.5), lineWidth: 1)
        )
    }

    // MARK: - Aura Description Card
    private var auraDescriptionCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Text("💫 Your Aura Vibe")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()
                }

                Text(result.auraDescription)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .lineSpacing(6)
            }
        }
    }

    // MARK: - Virtual Try-On Teaser
    private var virtualTryOnTeaser: some View {
        Button(action: { showPaywall = true }) {
            NeonCard(glowColor: .auraPrimary) {
                HStack(spacing: 15) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 30))
                        .foregroundStyle(LinearGradient.auraGlow)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Virtual Color Draping")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)

                        Text("See yourself in your best colors")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 15) {
            GlowButton(title: Constants.Copy.unlockFullReport, icon: "sparkles") {
                showPaywall = true
            }

            SecondaryButton(title: "Save to My Auras", icon: "bookmark") {
                // Save action
            }
        }
    }
}

// MARK: - Color Swatch Large
struct ColorSwatchLarge: View {
    let color: Color
    var isLocked: Bool = false
    var isSelected: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(color)
                .frame(width: 80, height: 100)
                .shadow(color: color.opacity(0.5), radius: isSelected ? 15 : 8)
                .scaleEffect(isSelected ? 1.1 : 1.0)

            if isLocked {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)

                Image(systemName: "lock.fill")
                    .foregroundColor(.white.opacity(0.8))
                    .font(.system(size: 24))
            }

            if isSelected {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white, lineWidth: 3)
            }
        }
        .animation(.spring(), value: isSelected)
    }
}

// MARK: - Preview
#Preview {
    ResultsView(
        result: AnalysisResult(
            season: .autumn,
            undertone: .warm,
            contrastLevel: .medium,
            confidence: 0.87,
            skinToneHex: "D4A373"
        ),
        capturedImage: nil,
        onDismiss: {}
    )
}
