//
//  GlassCard.swift
//  AuraGlow
//
//  Glassmorphism card component
//

import SwiftUI

// MARK: - Glass Card
struct GlassCard<Content: View>: View {
    let content: Content
    var cornerRadius: CGFloat = 20
    var padding: CGFloat = 20

    init(
        cornerRadius: CGFloat = 20,
        padding: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .opacity(0.8)
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.15),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.4),
                                Color.white.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 10)
    }
}

// MARK: - Neon Card
struct NeonCard<Content: View>: View {
    let content: Content
    var glowColor: Color = .auraPrimary
    var cornerRadius: CGFloat = 20

    init(
        glowColor: Color = .auraPrimary,
        cornerRadius: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.glowColor = glowColor
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.black.opacity(0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(glowColor, lineWidth: 2)
            )
            .shadow(color: glowColor.opacity(0.5), radius: 15, x: 0, y: 0)
            .shadow(color: glowColor.opacity(0.3), radius: 30, x: 0, y: 0)
    }
}

// MARK: - Color Swatch Card
struct ColorSwatchCard: View {
    let color: Color
    let name: String?
    let isLocked: Bool

    init(color: Color, name: String? = nil, isLocked: Bool = false) {
        self.color = color
        self.name = name
        self.isLocked = isLocked
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color)
                    .frame(width: 60, height: 60)
                    .shadow(color: color.opacity(0.5), radius: 8)

                if isLocked {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                    Image(systemName: "lock.fill")
                        .foregroundColor(.white.opacity(0.8))
                        .font(.system(size: 20))
                }
            }

            if let name = name {
                Text(name)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}

// MARK: - Season Badge
struct SeasonBadge: View {
    let season: ColorSeason
    var size: CGFloat = 80

    var body: some View {
        ZStack {
            // Gradient circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: season.primaryGradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: season.primaryGradient.first!.opacity(0.5), radius: 15)

            // Season emoji
            Text(season.emoji)
                .font(.system(size: size * 0.4))

            // Outer ring
            Circle()
                .stroke(
                    AngularGradient(
                        colors: season.primaryGradient + [season.primaryGradient.first!],
                        center: .center
                    ),
                    lineWidth: 3
                )
                .frame(width: size + 10, height: size + 10)
        }
    }
}

// MARK: - Previews
#Preview("Cards") {
    ZStack {
        LinearGradient.auraDark.ignoresSafeArea()

        ScrollView {
            VStack(spacing: 30) {
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Glass Card")
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        Text("Beautiful glassmorphism effect")
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)

                NeonCard(glowColor: .auraNeon) {
                    VStack {
                        Text("Neon Card")
                            .font(.title2.bold())
                            .foregroundColor(.auraNeon)
                        Text("With glowing border")
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding(.horizontal)

                HStack(spacing: 15) {
                    ColorSwatchCard(color: Color(hex: "A855F7"), name: "Purple")
                    ColorSwatchCard(color: Color(hex: "EC4899"), name: "Pink")
                    ColorSwatchCard(color: Color(hex: "3B82F6"), name: "Blue")
                    ColorSwatchCard(color: Color(hex: "10B981"), name: "Green", isLocked: true)
                }

                HStack(spacing: 20) {
                    SeasonBadge(season: .spring, size: 60)
                    SeasonBadge(season: .summer, size: 60)
                    SeasonBadge(season: .autumn, size: 60)
                    SeasonBadge(season: .winter, size: 60)
                }
            }
            .padding(.vertical, 30)
        }
    }
}
