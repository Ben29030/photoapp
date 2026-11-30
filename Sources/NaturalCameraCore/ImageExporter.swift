import CoreGraphics
import CoreImage
import Foundation
import ImageIO
import UniformTypeIdentifiers

public enum ExportFormat: String, Codable, Equatable, Sendable {
    case heif
    case jpeg

    public var fileExtension: String {
        switch self {
        case .heif: "heic"
        case .jpeg: "jpg"
        }
    }

    public var utTypeIdentifier: String {
        switch self {
        case .heif: UTType.heic.identifier
        case .jpeg: UTType.jpeg.identifier
        }
    }
}

public struct ExportOutput: Equatable, Sendable {
    public let data: Data
    public let format: ExportFormat
    public let dimensions: PixelDimensions
    public let colorSpaceName: String
}

public enum ImageExporterError: Error, Equatable, Sendable {
    case invalidExtent
    case invalidQuality(Double)
    case colorSpaceUnavailable
    case encodingFailed(ExportFormat)
    case emptyOutput
}

/// Renders `CIImage` outputs into SDR sRGB HEIF or JPEG bytes and saves unaltered DNGs.
public final class ImageExporter: @unchecked Sendable {
    private let context: CIContext

    public init(context: CIContext = CIContext()) {
        self.context = context
    }

    public func exportData(
        image: CIImage,
        format: ExportFormat = .heif,
        quality: Double = 0.92
    ) throws -> ExportOutput {
        guard (0.0...1.0).contains(quality) else {
            throw ImageExporterError.invalidQuality(quality)
        }

        let extent = image.extent
        guard !extent.isEmpty, !extent.isInfinite else {
            throw ImageExporterError.invalidExtent
        }

        guard let srgb = CGColorSpace(name: CGColorSpace.sRGB) else {
            throw ImageExporterError.colorSpaceUnavailable
        }

        // Normalize shifted origins to (0, 0) so encoded pixel bounds match extent dimensions.
        let normalized: CIImage
        if extent.origin == .zero {
            normalized = image
        } else {
            normalized = image.transformed(
                by: CGAffineTransform(translationX: -extent.origin.x, y: -extent.origin.y)
            )
        }

        let qualityKey = CIImageRepresentationOption(
            rawValue: kCGImageDestinationLossyCompressionQuality as String
        )
        let options: [CIImageRepresentationOption: Any] = [qualityKey: quality]

        let encoded: Data?
        switch format {
        case .heif:
            encoded = context.heifRepresentation(
                of: normalized,
                format: .RGBA8,
                colorSpace: srgb,
                options: options
            )
        case .jpeg:
            encoded = context.jpegRepresentation(
                of: normalized,
                colorSpace: srgb,
                options: options
            )
        }

        guard let encoded else {
            throw ImageExporterError.encodingFailed(format)
        }
        guard !encoded.isEmpty else {
            throw ImageExporterError.emptyOutput
        }

        return ExportOutput(
            data: encoded,
            format: format,
            dimensions: PixelDimensions(
                width: Int(extent.width.rounded()),
                height: Int(extent.height.rounded())
            ),
            colorSpaceName: "sRGB"
        )
    }

    public func writeExport(_ output: ExportOutput, to url: URL) throws {
        try output.data.write(to: url, options: .atomic)
    }

    public func writeOriginalDNG(_ dngData: Data, to url: URL) throws {
        guard !dngData.isEmpty else {
            throw ImageExporterError.emptyOutput
        }
        try dngData.write(to: url, options: .atomic)
    }
}
