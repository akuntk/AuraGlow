//
//  SmartCameraView.swift
//  AuraGlow
//
//  Premium camera interface with face guide and lighting detection
//

import SwiftUI
import AVFoundation

struct SmartCameraView: View {
    @StateObject private var viewModel = CameraViewModel()
    @State private var showAnalysis = false
    @State private var animatePulse = false

    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()

            // Camera Preview
            CameraPreviewView(session: viewModel.session)
                .ignoresSafeArea()

            // Overlay UI
            VStack(spacing: 0) {
                // Top Bar
                topBar

                Spacer()

                // Face Guide Oval
                faceGuideOverlay

                Spacer()

                // Lighting Indicator
                lightingIndicator
                    .padding(.bottom, 20)

                // Capture Button
                captureButton
                    .padding(.bottom, 40)
            }

            // Captured Image Preview
            if case .captured(let image) = viewModel.cameraState {
                capturedImageOverlay(image: image)
            }
        }
        .onAppear {
            viewModel.startSession()
        }
        .onDisappear {
            viewModel.stopSession()
        }
        .fullScreenCover(isPresented: $showAnalysis) {
            if let image = viewModel.capturedImage {
                ScanningAnimationView(capturedImage: image) {
                    showAnalysis = false
                    viewModel.reset()
                }
            }
        }
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Flash Toggle
            Button(action: { viewModel.toggleFlash() }) {
                Image(systemName: viewModel.isFlashEnabled ? "bolt.fill" : "bolt.slash.fill")
                    .font(.system(size: 22))
                    .foregroundColor(viewModel.isFlashEnabled ? .auraGold : .white)
                    .frame(width: 44, height: 44)
                    .glassmorphism(cornerRadius: 12)
            }

            Spacer()

            // Title
            Text("AuraGlow")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(LinearGradient.auraGlow)

            Spacer()

            // Placeholder for symmetry
            Color.clear
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    // MARK: - Face Guide Overlay
    private var faceGuideOverlay: some View {
        GeometryReader { geometry in
            let ovalWidth = geometry.size.width * Constants.UI.faceGuideWidthRatio
            let ovalHeight = geometry.size.height * Constants.UI.faceGuideHeightRatio

            ZStack {
                // Dark overlay with cutout
                Rectangle()
                    .fill(Color.black.opacity(0.5))
                    .mask(
                        ZStack {
                            Rectangle()
                            Ellipse()
                                .frame(width: ovalWidth, height: ovalHeight)
                                .blendMode(.destinationOut)
                        }
                        .compositingGroup()
                    )

                // Glowing oval border
                Ellipse()
                    .stroke(
                        AngularGradient(
                            colors: viewModel.isFaceDetected
                                ? [.auraNeon, .auraAccent, .auraPrimary, .auraNeon]
                                : [.white.opacity(0.5), .white.opacity(0.3)],
                            center: .center
                        ),
                        lineWidth: viewModel.isFaceDetected ? 3 : 2
                    )
                    .frame(width: ovalWidth, height: ovalHeight)
                    .shadow(color: viewModel.isFaceDetected ? .auraNeon.opacity(0.8) : .clear, radius: 10)
                    .scaleEffect(animatePulse ? 1.02 : 1.0)
                    .animation(
                        viewModel.isFaceDetected
                            ? .easeInOut(duration: 1.0).repeatForever(autoreverses: true)
                            : .default,
                        value: animatePulse
                    )

                // Face detection indicator
                VStack {
                    Spacer()
                        .frame(height: geometry.size.height * 0.15)

                    if !viewModel.isFaceDetected {
                        Text(Constants.Copy.faceNotDetected)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(20)
                    }

                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                animatePulse = true
            }
        }
    }

    // MARK: - Lighting Indicator
    private var lightingIndicator: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(viewModel.lightingCondition.color)
                .frame(width: 10, height: 10)
                .shadow(color: viewModel.lightingCondition.color.opacity(0.8), radius: 5)

            Text(viewModel.lightingCondition.message)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .glassmorphism(cornerRadius: 20)
    }

    // MARK: - Capture Button
    private var captureButton: some View {
        Button(action: {
            viewModel.capturePhoto()
        }) {
            ZStack {
                // Outer ring
                Circle()
                    .stroke(
                        LinearGradient.auraGlow,
                        lineWidth: 4
                    )
                    .frame(width: 80, height: 80)

                // Inner circle
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.white, .white.opacity(0.9)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 30
                        )
                    )
                    .frame(width: 66, height: 66)

                // Glow effect when ready
                if viewModel.isFaceDetected && viewModel.lightingCondition != .tooDark {
                    Circle()
                        .stroke(Color.auraNeon, lineWidth: 2)
                        .frame(width: 90, height: 90)
                        .opacity(animatePulse ? 0.8 : 0.3)
                        .scaleEffect(animatePulse ? 1.1 : 1.0)
                }
            }
        }
        .disabled(!viewModel.isFaceDetected || viewModel.lightingCondition == .tooDark)
        .opacity(viewModel.isFaceDetected && viewModel.lightingCondition != .tooDark ? 1.0 : 0.5)
    }

    // MARK: - Captured Image Overlay
    private func capturedImageOverlay(image: UIImage) -> some View {
        ZStack {
            Color.black.opacity(0.9).ignoresSafeArea()

            VStack(spacing: 30) {
                // Preview Image
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 300, maxHeight: 400)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(LinearGradient.auraGlow, lineWidth: 2)
                    )
                    .shadow(color: .auraPrimary.opacity(0.5), radius: 20)

                // Action Buttons
                HStack(spacing: 20) {
                    // Retake Button
                    Button(action: { viewModel.reset() }) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Retake")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(25)
                    }

                    // Analyze Button
                    Button(action: { showAnalysis = true }) {
                        HStack {
                            Image(systemName: "sparkles")
                            Text(Constants.Copy.scanButtonTitle)
                        }
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(LinearGradient.auraGlow)
                        .cornerRadius(25)
                        .shadow(color: .auraPrimary.opacity(0.5), radius: 10)
                    }
                }
            }
        }
        .transition(.opacity)
    }
}

// MARK: - Camera Preview UIViewRepresentable
struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.session = session
        return view
    }

    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {}
}

class CameraPreviewUIView: UIView {
    var session: AVCaptureSession? {
        didSet {
            guard let session = session else { return }
            previewLayer.session = session
        }
    }

    private lazy var previewLayer: AVCaptureVideoPreviewLayer = {
        let layer = AVCaptureVideoPreviewLayer()
        layer.videoGravity = .resizeAspectFill
        return layer
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.addSublayer(previewLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer.frame = bounds
    }
}

#Preview {
    SmartCameraView()
}
