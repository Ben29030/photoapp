import Foundation

public enum CaptureMode: String, Codable, Equatable, Sendable {
    case natural12
    case naturalHDR
    case naturalDetail24
    case comparison
}

/// Structured per-run diagnostic record required by `product.md` section 6.
public struct DiagnosticRun: Codable, Equatable, Sendable {
    public static let unverifiedLabel = "nicht verifiziert"

    public let timestampISO8601: String
    public let deviceModel: String
    public let osVersion: String
    public let camera: String
    public let requestedMode: CaptureMode
    public let activeConfiguration: String
    public let maxPhotoDimensions: PixelDimensions?
    public let availableBayerFormats: [String]
    public let maxBracketedCapturePhotoCount: Int?
    public let inputFileType: String?
    public let inputDimensions: PixelDimensions?
    public let outputFileType: String?
    public let outputDimensions: PixelDimensions?
    public let exposureTimeSeconds: Double?
    public let isoSpeed: Double?
    public let processingDurationMs: Int?
    public let inputByteCount: Int?
    public let outputByteCount: Int?
    public let fallbackReason: String?

    public init(
        timestampISO8601: String,
        deviceModel: String = DiagnosticRun.unverifiedLabel,
        osVersion: String = DiagnosticRun.unverifiedLabel,
        camera: String = DiagnosticRun.unverifiedLabel,
        requestedMode: CaptureMode,
        activeConfiguration: String = DiagnosticRun.unverifiedLabel,
        maxPhotoDimensions: PixelDimensions? = nil,
        availableBayerFormats: [String] = [],
        maxBracketedCapturePhotoCount: Int? = nil,
        inputFileType: String? = nil,
        inputDimensions: PixelDimensions? = nil,
        outputFileType: String? = nil,
        outputDimensions: PixelDimensions? = nil,
        exposureTimeSeconds: Double? = nil,
        isoSpeed: Double? = nil,
        processingDurationMs: Int? = nil,
        inputByteCount: Int? = nil,
        outputByteCount: Int? = nil,
        fallbackReason: String? = nil
    ) {
        self.timestampISO8601 = timestampISO8601
        self.deviceModel = deviceModel
        self.osVersion = osVersion
        self.camera = camera
        self.requestedMode = requestedMode
        self.activeConfiguration = activeConfiguration
        self.maxPhotoDimensions = maxPhotoDimensions
        self.availableBayerFormats = availableBayerFormats
        self.maxBracketedCapturePhotoCount = maxBracketedCapturePhotoCount
        self.inputFileType = inputFileType
        self.inputDimensions = inputDimensions
        self.outputFileType = outputFileType
        self.outputDimensions = outputDimensions
        self.exposureTimeSeconds = exposureTimeSeconds
        self.isoSpeed = isoSpeed
        self.processingDurationMs = processingDurationMs
        self.inputByteCount = inputByteCount
        self.outputByteCount = outputByteCount
        self.fallbackReason = fallbackReason
    }
}
