//
//  OnboardingView.swift
//  AuraGlow
//
//  3-slide onboarding with Gen Z aesthetic
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "sparkles",
            title: "Discover Your Glow",
            subtitle: "Your unique color energy is waiting to be revealed ✨",
            gradient: [Color(hex: "A855F7"), Color(hex: "EC4899")]
        ),
        OnboardingPage(
            icon: "camera.fill",
            title: "Quick Selfie Scan",
            subtitle: "Just one photo and our AI reads your vibe in seconds 📸",
            gradient: [Color(hex: "3B82F6"), Color(hex: "06B6D4")]
        ),
        OnboardingPage(
            icon: "paintpalette.fill",
            title: "Unlock Your Palette",
            subtitle: "Get your personalized color season and style guide 🎨",
            gradient: [Color(hex: "10B981"), Color(hex: "84CC16")]
        )
    ]

    var body: some View {
        ZStack {
            // Background
            LinearGradient.auraDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Page Indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(currentPage == index ? Color.auraPrimary : Color.white.opacity(0.3))
                            .frame(width: currentPage == index ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 40)

                // Continue / Get Started Button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        requestCameraPermission()
                    }
                }) {
                    HStack {
                        Text(currentPage < pages.count - 1 ? "Continue" : "Get Started")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(LinearGradient.auraGlow)
                    .cornerRadius(30)
                    .shadow(color: .auraPrimary.opacity(0.5), radius: 15)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 30)

                // Skip Button
                if currentPage < pages.count - 1 {
                    Button(action: {
                        withAnimation {
                            currentPage = pages.count - 1
                        }
                    }) {
                        Text("Skip")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.bottom, 20)
                }
            }
        }
    }

    private func requestCameraPermission() {
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                appState.completeOnboarding()
            }
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
    let gradient: [Color]
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var animateIcon = false

    var body: some View {
        VStack(spacing: 30) {
            Spacer()

            // Icon with glow
            ZStack {
                // Glow background
                Circle()
                    .fill(
                        RadialGradient(
                            colors: page.gradient + [.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                    .blur(radius: 30)
                    .opacity(0.6)

                // Icon circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: page.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .shadow(color: page.gradient.first!.opacity(0.5), radius: 20)

                // Icon
                Image(systemName: page.icon)
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(.white)
                    .scaleEffect(animateIcon ? 1.1 : 1.0)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    animateIcon = true
                }
            }

            // Title
            Text(page.title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)

            // Subtitle
            Text(page.subtitle)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
            Spacer()
        }
    }
}

import AVFoundation

#Preview {
    OnboardingView()
        .environmentObject(AppState())
}
