import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Pixel size reported by decoders or exporters.
public struct PixelDimensions: Codable, Equatable, Sendable {
    public let width: Int
    public let height: Int

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }
}

/// Extracted metadata from a decoded RAW source.
public struct DevelopedRAWMetadata: Codable, Equatable, Sendable {
    public let nativeSize: PixelDimensions
    public let outputSize: PixelDimensions
    public let exifOrientation: UInt32
    public let cameraMake: String?
    public let cameraModel: String?
    public let exposureTimeSeconds: Double?
    public let isoSpeed: Double?

    public init(
        nativeSize: PixelDimensions,
        outputSize: PixelDimensions,
        exifOrientation: UInt32,
        cameraMake: String? = nil,
        cameraModel: String? = nil,
        exposureTimeSeconds: Double? = nil,
        isoSpeed: Double? = nil
    ) {
        self.nativeSize = nativeSize
        self.outputSize = outputSize
        self.exifOrientation = exifOrientation
        self.cameraMake = cameraMake
        self.cameraModel = cameraModel
        self.exposureTimeSeconds = exposureTimeSeconds
        self.isoSpeed = isoSpeed
    }
}

/// Output of `RAWDeveloper` before format encoding.
public struct DevelopedRAW: @unchecked Sendable {
    public let image: CIImage
    public let preset: NaturalPreset
    public let metadata: DevelopedRAWMetadata
}

public enum RAWDeveloperError: Error, Equatable, Sendable {
    case emptyInput
    case unreadableRAW
    case unsupportedNonRAWInput
    case emptyOutputImage
}

/// Offline Bayer/DNG RAW decoder and preset processor backed by `CIRAWFilter`.
public struct RAWDeveloper: Sendable {
    public init() {}

    public func develop(
        dngURL: URL,
        preset: NaturalPreset = .naturalV1
    ) throws -> DevelopedRAW {
        guard let filter = CIRAWFilter(imageURL: dngURL) else {
            throw RAWDeveloperError.unreadableRAW
        }
        return try develop(filter: filter, preset: preset)
    }

    public func develop(
        dngData: Data,
        identifierHint: String? = UTType.rawImage.identifier,
        preset: NaturalPreset = .naturalV1
    ) throws -> DevelopedRAW {
        guard !dngData.isEmpty else {
            throw RAWDeveloperError.emptyInput
        }
        guard let filter = CIRAWFilter(imageData: dngData, identifierHint: identifierHint) else {
            throw RAWDeveloperError.unreadableRAW
        }
        return try develop(filter: filter, preset: preset)
    }

    private func develop(filter: CIRAWFilter, preset: NaturalPreset) throws -> DevelopedRAW {
        let nativeSize = filter.nativeSize
        guard nativeSize.width > 0, nativeSize.height > 0 else {
            throw RAWDeveloperError.unreadableRAW
        }
        // CIRAWFilter silently decodes JPEG/HEIF inputs with only `.none` in supportedDecoderVersions.
        guard filter.supportedDecoderVersions.contains(where: { $0 != .none }) else {
            throw RAWDeveloperError.unsupportedNonRAWInput
        }

        filter.scaleFactor = 1.0
        filter.extendedDynamicRangeAmount = 0.0
        filter.isGamutMappingEnabled = true
        filter.exposure = preset.exposureEV
        filter.boostAmount = preset.boostAmount
        filter.boostShadowAmount = preset.boostShadowAmount

        if let neutralTemperature = preset.neutralTemperature {
            filter.neutralTemperature = neutralTemperature
        }
        if let neutralTint = preset.neutralTint {
            filter.neutralTint = neutralTint
        }
        if let localToneMapAmount = preset.localToneMapAmount, filter.isLocalToneMapSupported {
            filter.localToneMapAmount = localToneMapAmount
        }
        if let contrastAmount = preset.contrastAmount, filter.isContrastSupported {
            filter.contrastAmount = contrastAmount
        }
        if let detailAmount = preset.detailAmount, filter.isDetailSupported {
            filter.detailAmount = detailAmount
        }
        if filter.isLuminanceNoiseReductionSupported {
            filter.luminanceNoiseReductionAmount = preset.luminanceNoiseReduction
        }
        if filter.isColorNoiseReductionSupported {
            filter.colorNoiseReductionAmount = preset.colorNoiseReduction
        }
        if filter.isSharpnessSupported {
            filter.sharpnessAmount = preset.sharpness
        }

        guard var output = filter.outputImage,
              !output.extent.isEmpty,
              !output.extent.isInfinite else {
            throw RAWDeveloperError.emptyOutputImage
        }

        if preset.saturation != 1.0 {
            let colorControls = CIFilter.colorControls()
            colorControls.inputImage = output
            colorControls.saturation = preset.saturation
            if let saturated = colorControls.outputImage {
                output = saturated
            }
        }

        let props = filter.properties
        let tiff = props[kCGImagePropertyTIFFDictionary] as? [AnyHashable: Any]
        let exif = props[kCGImagePropertyExifDictionary] as? [AnyHashable: Any]
        let isoList = exif?[kCGImagePropertyExifISOSpeedRatings] as? [NSNumber]

        let metadata = DevelopedRAWMetadata(
            nativeSize: PixelDimensions(
                width: Int(nativeSize.width.rounded()),
                height: Int(nativeSize.height.rounded())
            ),
            outputSize: PixelDimensions(
                width: Int(output.extent.width.rounded()),
                height: Int(output.extent.height.rounded())
            ),
            exifOrientation: filter.orientation.rawValue,
            cameraMake: tiff?[kCGImagePropertyTIFFMake] as? String,
            cameraModel: tiff?[kCGImagePropertyTIFFModel] as? String,
            exposureTimeSeconds: exif?[kCGImagePropertyExifExposureTime] as? Double,
            isoSpeed: isoList?.first?.doubleValue
        )

        return DevelopedRAW(image: output, preset: preset, metadata: metadata)
    }
}
