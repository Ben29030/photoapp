import AVFoundation
import Foundation
import NaturalCameraCore
import UIKit

/// Snapshot of device camera capabilities queried at runtime without fabricating unverified values.
public struct CaptureCapabilitiesSnapshot: Codable, Equatable, Sendable {
    public let deviceModel: String
    public let osVersion: String
    public let cameraName: String?
    public let cameraDeviceType: String?
    public let supportedMaxPhotoDimensions: [PixelDimensions]
    public let configuredMaxPhotoDimensions: PixelDimensions?
    public let availableBayerRawFormats: [String]
    public let availableProRawFormats: [String]
    public let selectedBayerRawFormat: String?
    public let maxBracketedCapturePhotoCount: Int
    public let notes: [String]

    public var isBayerRawSupported: Bool {
        selectedBayerRawFormat != nil
    }
}

public enum CaptureCapabilities {
    public static func selectPreferredBayerFormat(
        from rawPixelFormats: [OSType],
        isBayer: (OSType) -> Bool = { AVCapturePhotoOutput.isBayerRAWPixelFormat($0) }
    ) -> OSType? {
        rawPixelFormats.first(where: isBayer)
    }

    /// Chooses the largest Bayer-targeted dimension up to ~12.5 MP when available, falling back to the max supported dimension.
    public static func selectP0PhotoDimensions(from supported: [PixelDimensions]) -> PixelDimensions? {
        guard !supported.isEmpty else { return nil }
        let twelveMPOrLess = supported.filter { $0.width * $0.height <= 12_600_000 }
        let pool = twelveMPOrLess.isEmpty ? supported : twelveMPOrLess
        return pool.max { ($0.width * $0.height) < ($1.width * $1.height) }
    }

    public static func fourCCString(_ format: OSType) -> String {
        let bytes: [UInt8] = [
            UInt8((format >> 24) & 0xFF),
            UInt8((format >> 16) & 0xFF),
            UInt8((format >> 8) & 0xFF),
            UInt8(format & 0xFF),
        ]
        if bytes.allSatisfy({ $0 >= 32 && $0 <= 126 }),
           let ascii = String(bytes: bytes, encoding: .ascii) {
            return ascii
        }
        return String(format: "0x%08X", format)
    }

    public static func deviceMachineIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(cString: $0)
            }
        }
    }

    @MainActor
    public static func inspect(
        device: AVCaptureDevice?,
        photoOutput: AVCapturePhotoOutput?,
        configuredDimensions: PixelDimensions?
    ) -> CaptureCapabilitiesSnapshot {
        let osVersion = UIDevice.current.systemVersion
        let machine = deviceMachineIdentifier()
        var notes: [String] = []

        guard let device, let photoOutput else {
            notes.append("Keine rückseitige 1×-Kamera in dieser Umgebung verfügbar (z. B. Simulator).")
            return CaptureCapabilitiesSnapshot(
                deviceModel: machine,
                osVersion: osVersion,
                cameraName: nil,
                cameraDeviceType: nil,
                supportedMaxPhotoDimensions: [],
                configuredMaxPhotoDimensions: nil,
                availableBayerRawFormats: [],
                availableProRawFormats: [],
                selectedBayerRawFormat: nil,
                maxBracketedCapturePhotoCount: 0,
                notes: notes
            )
        }

        let supportedDimensions = device.activeFormat.supportedMaxPhotoDimensions
            .map { PixelDimensions(width: Int($0.width), height: Int($0.height)) }

        let allRawTypes = photoOutput.availableRawPhotoPixelFormatTypes
        let bayerTypes = allRawTypes.filter { AVCapturePhotoOutput.isBayerRAWPixelFormat($0) }
        let proRawTypes = allRawTypes.filter { AVCapturePhotoOutput.isAppleProRAWPixelFormat($0) }
        let preferredBayer = selectPreferredBayerFormat(from: allRawTypes)

        if preferredBayer == nil {
            notes.append("Kein Bayer-RAW-Format in availableRawPhotoPixelFormatTypes gemeldet.")
        }
        if photoOutput.maxBracketedCapturePhotoCount < 3 {
            notes.append("maxBracketedCapturePhotoCount=\(photoOutput.maxBracketedCapturePhotoCount) (< 3 für P1-Reihe).")
        }

        return CaptureCapabilitiesSnapshot(
            deviceModel: machine,
            osVersion: osVersion,
            cameraName: device.localizedName,
            cameraDeviceType: device.deviceType.rawValue,
            supportedMaxPhotoDimensions: supportedDimensions,
            configuredMaxPhotoDimensions: configuredDimensions,
            availableBayerRawFormats: bayerTypes.map(fourCCString),
            availableProRawFormats: proRawTypes.map(fourCCString),
            selectedBayerRawFormat: preferredBayer.map(fourCCString),
            maxBracketedCapturePhotoCount: photoOutput.maxBracketedCapturePhotoCount,
            notes: notes
        )
    }
}
