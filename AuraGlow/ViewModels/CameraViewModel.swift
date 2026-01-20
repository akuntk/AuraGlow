//
//  CameraViewModel.swift
//  AuraGlow
//
//  AVFoundation camera logic with face detection and lighting analysis
//

import SwiftUI
import AVFoundation
import Vision
import Combine

// MARK: - Camera State
enum CameraState: Equatable {
    case idle
    case starting
    case running
    case capturing
    case captured(UIImage)
    case error(String)

    static func == (lhs: CameraState, rhs: CameraState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.starting, .starting), (.running, .running), (.capturing, .capturing):
            return true
        case (.captured, .captured), (.error, .error):
            return true
        default:
            return false
        }
    }
}

// MARK: - Lighting Condition
enum LightingCondition {
    case tooDark
    case acceptable
    case optimal

    var message: String {
        switch self {
        case .tooDark: return Constants.Copy.lightingWarning
        case .acceptable: return "Lighting OK"
        case .optimal: return Constants.Copy.perfectLighting
        }
    }

    var color: Color {
        switch self {
        case .tooDark: return .red
        case .acceptable: return .yellow
        case .optimal: return .auraNeon
        }
    }
}

// MARK: - Camera ViewModel
@MainActor
class CameraViewModel: NSObject, ObservableObject {

    // MARK: - Published Properties
    @Published var cameraState: CameraState = .idle
    @Published var lightingCondition: LightingCondition = .acceptable
    @Published var isFaceDetected: Bool = false
    @Published var faceRect: CGRect = .zero
    @Published var currentLuminosity: CGFloat = 0.5
    @Published var capturedImage: UIImage?
    @Published var isFlashEnabled: Bool = false

    // MARK: - AVFoundation Properties
    private let captureSession = AVCaptureSession()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var photoOutput = AVCapturePhotoOutput()
    private var currentDevice: AVCaptureDevice?

    // MARK: - Vision
    private var faceDetectionRequest: VNDetectFaceRectanglesRequest?
    private let videoDataOutputQueue = DispatchQueue(label: "VideoDataOutput", qos: .userInteractive)

    // MARK: - Haptics
    private let impactFeedback = UIImpactFeedbackGenerator(style: Constants.Haptics.captureImpact)
    private let notificationFeedback = UINotificationFeedbackGenerator()

    // MARK: - Initialization
    override init() {
        super.init()
        setupFaceDetection()
        impactFeedback.prepare()
        notificationFeedback.prepare()
    }

    // MARK: - Camera Session
    var session: AVCaptureSession {
        captureSession
    }

    func startSession() {
        guard cameraState == .idle else { return }
        cameraState = .starting

        Task {
            await setupCamera()
        }
    }

    func stopSession() {
        videoDataOutputQueue.async { [weak self] in
            self?.captureSession.stopRunning()
        }
        cameraState = .idle
    }

    // MARK: - Setup Camera
    private func setupCamera() async {
        // Check authorization
        let status = AVCaptureDevice.authorizationStatus(for: .video)

        switch status {
        case .authorized:
            await configureSession()
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            if granted {
                await configureSession()
            } else {
                cameraState = .error("Camera access denied")
            }
        case .denied, .restricted:
            cameraState = .error("Camera access denied. Please enable in Settings.")
        @unknown default:
            cameraState = .error("Unknown camera authorization status")
        }
    }

    private func configureSession() async {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo

        // Get front camera
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            cameraState = .error("Front camera not available")
            captureSession.commitConfiguration()
            return
        }

        currentDevice = camera

        do {
            // Add input
            let input = try AVCaptureDeviceInput(device: camera)
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }

            // Add video output for real-time analysis
            videoOutput.setSampleBufferDelegate(self, queue: videoDataOutputQueue)
            videoOutput.alwaysDiscardsLateVideoFrames = true
            videoOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]

            if captureSession.canAddOutput(videoOutput) {
                captureSession.addOutput(videoOutput)
            }

            // Add photo output
            if captureSession.canAddOutput(photoOutput) {
                captureSession.addOutput(photoOutput)
                photoOutput.isHighResolutionCaptureEnabled = true
            }

            captureSession.commitConfiguration()

            // Start running on background thread
            videoDataOutputQueue.async { [weak self] in
                self?.captureSession.startRunning()
            }

            cameraState = .running

        } catch {
            cameraState = .error("Failed to setup camera: \(error.localizedDescription)")
            captureSession.commitConfiguration()
        }
    }

    // MARK: - Face Detection Setup
    private func setupFaceDetection() {
        faceDetectionRequest = VNDetectFaceRectanglesRequest { [weak self] request, error in
            guard error == nil,
                  let results = request.results as? [VNFaceObservation],
                  let face = results.first else {
                Task { @MainActor in
                    self?.isFaceDetected = false
                    self?.faceRect = .zero
                }
                return
            }

            Task { @MainActor in
                self?.isFaceDetected = true
                self?.faceRect = face.boundingBox
            }
        }
    }

    // MARK: - Capture Photo
    func capturePhoto() {
        guard cameraState == .running, isFaceDetected else {
            notificationFeedback.notificationOccurred(.error)
            return
        }

        guard lightingCondition != .tooDark else {
            notificationFeedback.notificationOccurred(.warning)
            return
        }

        cameraState = .capturing
        impactFeedback.impactOccurred()

        let settings = AVCapturePhotoSettings()
        settings.flashMode = isFlashEnabled ? .on : .off
        settings.isHighResolutionPhotoEnabled = true

        photoOutput.capturePhoto(with: settings, delegate: self)
    }

    // MARK: - Toggle Flash
    func toggleFlash() {
        isFlashEnabled.toggle()
        impactFeedback.impactOccurred(intensity: 0.5)
    }

    // MARK: - Luminosity Analysis
    private func analyzeLuminosity(from sampleBuffer: CMSampleBuffer) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }

        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        let baseAddress = CVPixelBufferGetBaseAddress(pixelBuffer)

        let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
        let buffer = baseAddress?.assumingMemoryBound(to: UInt8.self)

        var totalLuminance: CGFloat = 0
        let sampleStep = 10 // Sample every 10th pixel for performance

        for y in stride(from: 0, to: height, by: sampleStep) {
            for x in stride(from: 0, to: width, by: sampleStep) {
                let offset = y * bytesPerRow + x * 4
                guard let buffer = buffer else { continue }

                let b = CGFloat(buffer[offset]) / 255.0
                let g = CGFloat(buffer[offset + 1]) / 255.0
                let r = CGFloat(buffer[offset + 2]) / 255.0

                // Calculate luminance using standard formula
                let luminance = 0.299 * r + 0.587 * g + 0.114 * b
                totalLuminance += luminance
            }
        }

        let pixelCount = CGFloat((width / sampleStep) * (height / sampleStep))
        let averageLuminosity = totalLuminance / pixelCount

        Task { @MainActor in
            self.currentLuminosity = averageLuminosity
            self.updateLightingCondition(luminosity: averageLuminosity)
        }
    }

    private func updateLightingCondition(luminosity: CGFloat) {
        if luminosity < Constants.Camera.minimumLuminosity {
            lightingCondition = .tooDark
        } else if luminosity >= Constants.Camera.optimalLuminosity {
            lightingCondition = .optimal
        } else {
            lightingCondition = .acceptable
        }
    }

    // MARK: - Reset
    func reset() {
        capturedImage = nil
        cameraState = .running
    }
}

// MARK: - Video Output Delegate
extension CameraViewModel: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // Analyze luminosity
        Task { @MainActor in
            analyzeLuminosity(from: sampleBuffer)
        }

        // Perform face detection
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer),
              let faceDetectionRequest = faceDetectionRequest else { return }

        let imageRequestHandler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .leftMirrored)

        do {
            try imageRequestHandler.perform([faceDetectionRequest])
        } catch {
            print("Face detection error: \(error)")
        }
    }
}

// MARK: - Photo Capture Delegate
extension CameraViewModel: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        Task { @MainActor in
            if let error = error {
                cameraState = .error("Photo capture failed: \(error.localizedDescription)")
                notificationFeedback.notificationOccurred(.error)
                return
            }

            guard let imageData = photo.fileDataRepresentation(),
                  let image = UIImage(data: imageData) else {
                cameraState = .error("Failed to process photo")
                return
            }

            // Mirror the image (front camera)
            let mirroredImage = UIImage(cgImage: image.cgImage!, scale: image.scale, orientation: .leftMirrored)

            capturedImage = mirroredImage
            cameraState = .captured(mirroredImage)
            notificationFeedback.notificationOccurred(.success)
        }
    }
}
