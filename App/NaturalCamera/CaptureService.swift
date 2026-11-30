@preconcurrency import AVFoundation
import CoreMedia
import Foundation
import ImageIO
import NaturalCameraCore
import UIKit

public struct CapturedRAWPayload: Sendable {
    public let dngData: Data
    public let resolvedDimensions: PixelDimensions?
    public let exposureTimeSeconds: Double?
    public let isoSpeed: Double?
    public let timestampISO8601: String
}

public enum CaptureServiceError: LocalizedError, Equatable, Sendable {
    case permissionDenied
    case rearWideCameraUnavailable
    case sessionNotConfigured
    case bayerRawUnavailable
    case captureFailed(String)
    case nonRawPhotoDelivered
    case emptyDngData

    public var errorDescription: String? {
        switch self {
        case .permissionDenied:
            "Kamerazugriff nicht erteilt. Bitte in den iOS-Einstellungen erlauben."
        case .rearWideCameraUnavailable:
            "Rückseitige 1×-Kamera nicht verfügbar (im Simulator normal)."
        case .sessionNotConfigured:
            "Kamerasitzung ist noch nicht bereit."
        case .bayerRawUnavailable:
            "Kein natives Bayer-RAW-Format verfügbar; stiller Fallback auf JPEG/HEIF/ProRAW deaktiviert."
        case .captureFailed(let detail):
            "Aufnahme fehlgeschlagen: \(detail)"
        case .nonRawPhotoDelivered:
            "Gelieferte Aufnahme ist kein RAW-Foto."
        case .emptyDngData:
            "Aufnahme lieferte keine DNG-Daten."
        }
    }
}

@MainActor
@Observable
public final class CaptureService {
    public let session = AVCaptureSession()
    public private(set) var authorizationStatus: AVAuthorizationStatus
    public private(set) var capabilities: CaptureCapabilitiesSnapshot
    public private(set) var isSessionRunning = false
    public private(set) var setupError: CaptureServiceError?

    private let sessionQueue = DispatchQueue(label: "com.naturalcamera.session")
    private var photoOutput: AVCapturePhotoOutput?
    private var activeDevice: AVCaptureDevice?
    private var configuredP0Dimensions: PixelDimensions?
    private var preferredBayerFormat: OSType?
    private var activeDelegates: [Int64: PhotoCaptureDelegate] = [:]

    public init() {
        self.authorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
        self.capabilities = CaptureCapabilities.inspect(
            device: nil,
            photoOutput: nil,
            configuredDimensions: nil
        )
    }

    public func prepareSession() async {
        let current = AVCaptureDevice.authorizationStatus(for: .video)
        authorizationStatus = current

        if current == .notDetermined {
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            authorizationStatus = granted ? .authorized : .denied
        }

        guard authorizationStatus == .authorized else {
            setupError = .permissionDenied
            return
        }

        setupError = nil
        do {
            let configResult = try await configureSessionOnQueue()
            self.activeDevice = configResult.device
            self.photoOutput = configResult.output
            self.configuredP0Dimensions = configResult.configuredDimensions
            self.preferredBayerFormat = configResult.bayerFormat
            self.capabilities = CaptureCapabilities.inspect(
                device: configResult.device,
                photoOutput: configResult.output,
                configuredDimensions: configResult.configuredDimensions
            )
            self.isSessionRunning = true
        } catch let error as CaptureServiceError {
            self.setupError = error
            self.capabilities = CaptureCapabilities.inspect(
                device: nil,
                photoOutput: nil,
                configuredDimensions: nil
            )
            self.isSessionRunning = false
        } catch {
            self.setupError = .captureFailed(error.localizedDescription)
            self.isSessionRunning = false
        }
    }

    public func stopSession() {
        let session = self.session
        sessionQueue.async {
            if session.isRunning {
                session.stopRunning()
            }
        }
        isSessionRunning = false
    }

    public func captureBayerRAW() async throws -> CapturedRAWPayload {
        guard let photoOutput, let activeDevice, isSessionRunning else {
            throw CaptureServiceError.sessionNotConfigured
        }
        guard let bayerFormat = preferredBayerFormat else {
            throw CaptureServiceError.bayerRawUnavailable
        }

        let settings = AVCapturePhotoSettings(rawPixelFormatType: bayerFormat)
        // Bayer RAW requires speed prioritization and 1.0 zoom/scale without ProRAW fallback.
        settings.photoQualityPrioritization = .speed
        if let dims = configuredP0Dimensions {
            settings.maxPhotoDimensions = CMVideoDimensions(
                width: Int32(dims.width),
                height: Int32(dims.height)
            )
        }

        let settingsID = settings.uniqueID
        return try await withCheckedThrowingContinuation { continuation in
            let delegate = PhotoCaptureDelegate { [weak self] result in
                Task { @MainActor [weak self] in
                    self?.activeDelegates.removeValue(forKey: settingsID)
                    continuation.resume(with: result)
                }
            }
            activeDelegates[settingsID] = delegate

            sessionQueue.async {
                if activeDevice.videoZoomFactor != 1.0 {
                    do {
                        try activeDevice.lockForConfiguration()
                        activeDevice.videoZoomFactor = 1.0
                        activeDevice.unlockForConfiguration()
                    } catch {
                        delegate.failEarly(
                            CaptureServiceError.captureFailed("Zoom konnte nicht auf 1.0 zurückgesetzt werden: \(error.localizedDescription)")
                        )
                        return
                    }
                }
                if let connection = photoOutput.connection(with: .video),
                   connection.videoScaleAndCropFactor != 1.0 {
                    connection.videoScaleAndCropFactor = 1.0
                }
                photoOutput.capturePhoto(with: settings, delegate: delegate)
            }
        }
    }

    private struct SessionConfigResult: @unchecked Sendable {
        let device: AVCaptureDevice
        let output: AVCapturePhotoOutput
        let configuredDimensions: PixelDimensions?
        let bayerFormat: OSType?
    }

    private func configureSessionOnQueue() async throws -> SessionConfigResult {
        let session = self.session
        return try await withCheckedThrowingContinuation { continuation in
            sessionQueue.async {
                do {
                    let discovery = AVCaptureDevice.DiscoverySession(
                        deviceTypes: [.builtInWideAngleCamera],
                        mediaType: .video,
                        position: .back
                    )
                    guard let rearCamera = discovery.devices.first else {
                        throw CaptureServiceError.rearWideCameraUnavailable
                    }

                    session.beginConfiguration()
                    defer { session.commitConfiguration() }

                    session.sessionPreset = .photo
                    for existingInput in session.inputs {
                        session.removeInput(existingInput)
                    }
                    for existingOutput in session.outputs {
                        session.removeOutput(existingOutput)
                    }

                    let input = try AVCaptureDeviceInput(device: rearCamera)
                    guard session.canAddInput(input) else {
                        throw CaptureServiceError.captureFailed("Kamera-Input konnte nicht hinzugefügt werden.")
                    }
                    session.addInput(input)

                    let output = AVCapturePhotoOutput()
                    guard session.canAddOutput(output) else {
                        throw CaptureServiceError.captureFailed("Foto-Output konnte nicht hinzugefügt werden.")
                    }
                    session.addOutput(output)

                    // Keep ProRAW disabled so Bayer RAW formats stay unambiguous.
                    if output.isAppleProRAWSupported {
                        output.isAppleProRAWEnabled = false
                    }

                    let supported = rearCamera.activeFormat.supportedMaxPhotoDimensions
                        .map { PixelDimensions(width: Int($0.width), height: Int($0.height)) }
                    let p0Dimensions = CaptureCapabilities.selectP0PhotoDimensions(from: supported)
                    if let maxSupported = supported.max(by: { ($0.width * $0.height) < ($1.width * $1.height) }) {
                        output.maxPhotoDimensions = CMVideoDimensions(
                            width: Int32(maxSupported.width),
                            height: Int32(maxSupported.height)
                        )
                    }

                    let bayerFormat = CaptureCapabilities.selectPreferredBayerFormat(
                        from: output.availableRawPhotoPixelFormatTypes
                    )

                    if !session.isRunning {
                        session.startRunning()
                    }

                    continuation.resume(returning: SessionConfigResult(
                        device: rearCamera,
                        output: output,
                        configuredDimensions: p0Dimensions,
                        bayerFormat: bayerFormat
                    ))
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

private final class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    private let completion: (Result<CapturedRAWPayload, Error>) -> Void
    private var finished = false

    init(completion: @escaping (Result<CapturedRAWPayload, Error>) -> Void) {
        self.completion = completion
    }

    func failEarly(_ error: Error) {
        guard !finished else { return }
        finished = true
        completion(.failure(error))
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        guard !finished else { return }
        finished = true

        if let error {
            completion(.failure(CaptureServiceError.captureFailed(error.localizedDescription)))
            return
        }
        guard photo.isRawPhoto else {
            completion(.failure(CaptureServiceError.nonRawPhotoDelivered))
            return
        }
        guard let dngData = photo.fileDataRepresentation(), !dngData.isEmpty else {
            completion(.failure(CaptureServiceError.emptyDngData))
            return
        }

        let dims = photo.resolvedSettings.rawPhotoDimensions
        let resolvedDimensions = (dims.width > 0 && dims.height > 0)
            ? PixelDimensions(width: Int(dims.width), height: Int(dims.height))
            : nil
        let exif = photo.metadata[kCGImagePropertyExifDictionary as String] as? [String: Any]
        let exposureTime = exif?[kCGImagePropertyExifExposureTime as String] as? Double
        let isoList = exif?[kCGImagePropertyExifISOSpeedRatings as String] as? [NSNumber]

        let payload = CapturedRAWPayload(
            dngData: dngData,
            resolvedDimensions: resolvedDimensions,
            exposureTimeSeconds: exposureTime,
            isoSpeed: isoList?.first?.doubleValue,
            timestampISO8601: ISO8601DateFormatter().string(from: Date())
        )
        completion(.success(payload))
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings,
        error: Error?
    ) {
        guard !finished else { return }
        finished = true
        let message = error?.localizedDescription ?? "Unvollständiger Capture-Abschluss ohne RAW-Daten."
        completion(.failure(CaptureServiceError.captureFailed(message)))
    }
}
