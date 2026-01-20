//
//  ScanningAnimationView.swift
//  AuraGlow
//
//  High-tech magical scanning animation
//

import SwiftUI

struct ScanningAnimationView: View {
    let capturedImage: UIImage
    let onComplete: () -> Void

    @State private var scanProgress: CGFloat = 0
    @State private var currentPhase = 0
    @State private var showResult = false
    @State private var particleOpacity: Double = 0
    @State private var glowIntensity: Double = 0

    private let phases = [
        Constants.Copy.analysisStarting,
        Constants.Copy.analysisSkinTone,
        Constants.Copy.analysisEyeColor,
        Constants.Copy.analysisCalculating,
        Constants.Copy.analysisComplete
    ]

    var body: some View {
        ZStack {
            // Background
            LinearGradient.auraDark
                .ignoresSafeArea()

            // Particle effect background
            ParticleEffectView()
                .opacity(particleOpacity)

            VStack(spacing: 40) {
                Spacer()

                // Scanning Image Container
                ZStack {
                    // Glow behind image
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.auraPrimary.opacity(0.6), .clear],
                                center: .center,
                                startRadius: 50,
                                endRadius: 200
                            )
                        )
                        .frame(width: 350, height: 350)
                        .blur(radius: 30)
                        .opacity(glowIntensity)

                    // User photo
                    Image(uiImage: capturedImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 250, height: 320)
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(
                                    AngularGradient(
                                        colors: [.auraPrimary, .auraSecondary, .auraAccent, .auraPrimary],
                                        center: .center,
                                        angle: .degrees(scanProgress * 360)
                                    ),
                                    lineWidth: 3
                                )
                        )
                        .shadow(color: .auraPrimary.opacity(0.5), radius: 20)

                    // Scanning line effect
                    if !showResult {
                        ScanLineView(progress: scanProgress)
                            .frame(width: 250, height: 320)
                            .clipShape(RoundedRectangle(cornerRadius: 30))
                    }
                }

                // Phase Text
                Text(phases[min(currentPhase, phases.count - 1)])
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(LinearGradient.auraGlow)
                    .multilineTextAlignment(.center)
                    .animation(.easeInOut, value: currentPhase)

                // Progress Bar
                if !showResult {
                    ProgressBarView(progress: scanProgress)
                        .frame(width: 250, height: 6)
                }

                Spacer()

                // Continue Button (after scan complete)
                if showResult {
                    Button(action: {
                        // Navigate to results
                        onComplete()
                    }) {
                        HStack {
                            Text("View Your Aura")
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
                    .padding(.horizontal, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Spacer()
                    .frame(height: 50)
            }
        }
        .onAppear {
            startScanAnimation()
        }
    }

    private func startScanAnimation() {
        // Animate particles
        withAnimation(.easeIn(duration: 0.5)) {
            particleOpacity = 1
        }

        // Animate glow
        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
            glowIntensity = 1
        }

        // Progress animation
        let totalDuration = Constants.Animation.scanning

        // Phase transitions
        for (index, _) in phases.enumerated() {
            let delay = (totalDuration / Double(phases.count)) * Double(index)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    currentPhase = index
                }
            }
        }

        // Scan progress
        withAnimation(.linear(duration: totalDuration)) {
            scanProgress = 1.0
        }

        // Show result
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration + 0.5) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                showResult = true
            }

            // Haptic feedback
            let feedback = UINotificationFeedbackGenerator()
            feedback.notificationOccurred(.success)
        }
    }
}

// MARK: - Scan Line View
struct ScanLineView: View {
    let progress: CGFloat

    var body: some View {
        GeometryReader { geometry in
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            .clear,
                            .auraNeon.opacity(0.8),
                            .white,
                            .auraNeon.opacity(0.8),
                            .clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 3)
                .blur(radius: 2)
                .shadow(color: .auraNeon, radius: 10)
                .offset(y: geometry.size.height * progress)
        }
    }
}

// MARK: - Progress Bar View
struct ProgressBarView: View {
    let progress: CGFloat

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                Capsule()
                    .fill(Color.white.opacity(0.2))

                // Progress
                Capsule()
                    .fill(LinearGradient.auraGlow)
                    .frame(width: geometry.size.width * progress)

                // Glow
                Capsule()
                    .fill(Color.auraNeon)
                    .frame(width: geometry.size.width * progress)
                    .blur(radius: 5)
                    .opacity(0.5)
            }
        }
    }
}

// MARK: - Particle Effect View
struct ParticleEffectView: View {
    @State private var particles: [Particle] = []

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .opacity(particle.opacity)
                        .blur(radius: particle.size / 4)
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
                animateParticles(in: geometry.size)
            }
        }
    }

    private func generateParticles(in size: CGSize) {
        particles = (0..<30).map { _ in
            Particle(
                position: CGPoint(
                    x: CGFloat.random(in: 0...size.width),
                    y: CGFloat.random(in: 0...size.height)
                ),
                size: CGFloat.random(in: 3...8),
                color: [Color.auraPrimary, .auraSecondary, .auraAccent, .auraNeon].randomElement()!,
                opacity: Double.random(in: 0.3...0.7)
            )
        }
    }

    private func animateParticles(in size: CGSize) {
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            for i in particles.indices {
                withAnimation(.linear(duration: 0.05)) {
                    particles[i].position.y -= 1
                    particles[i].position.x += CGFloat.random(in: -0.5...0.5)

                    if particles[i].position.y < 0 {
                        particles[i].position.y = size.height
                        particles[i].position.x = CGFloat.random(in: 0...size.width)
                    }
                }
            }
        }
    }
}

struct Particle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat
    var color: Color
    var opacity: Double
}

#Preview {
    ScanningAnimationView(capturedImage: UIImage(systemName: "person.fill")!) {
        print("Complete")
    }
}
