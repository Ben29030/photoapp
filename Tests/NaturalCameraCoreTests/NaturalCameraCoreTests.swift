import CoreImage
import Foundation
import ImageIO
import Testing
@testable import NaturalCameraCore

@Test func presetDefaultsAreVersionedAndCodable() throws {
    for (preset, expectedVersion) in [(NaturalPreset.naturalV1, 1), (NaturalPreset.naturalV2, 2)] {
        #expect(preset.id == "natural")
        #expect(preset.version == expectedVersion)
        #expect(preset.saturation < 1.0)

        let encoded = try JSONEncoder().encode(preset)
        let decoded = try JSONDecoder().decode(NaturalPreset.self, from: encoded)
        #expect(decoded == preset)
    }
    #expect(NaturalPreset.naturalV2.detailAmount == 0.25)
}

@Test func rawDeveloperRejectsEmptyAndNonRawInputs() throws {
    let developer = RAWDeveloper()

    #expect(throws: RAWDeveloperError.emptyInput) {
        _ = try developer.develop(dngData: Data())
    }

    let invalidBytes = Data("not-a-dng".utf8)
    #expect(throws: RAWDeveloperError.unreadableRAW) {
        _ = try developer.develop(dngData: invalidBytes)
    }

    let missingURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("missing-\(UUID().uuidString).dng")
    #expect(throws: RAWDeveloperError.unreadableRAW) {
        _ = try developer.develop(dngURL: missingURL)
    }

    let exporter = ImageExporter()
    let synthetic = CIImage(color: .gray).cropped(to: CGRect(x: 0, y: 0, width: 16, height: 16))
    for format in [ExportFormat.jpeg, ExportFormat.heif] {
        let nonRaw = try exporter.exportData(image: synthetic, format: format)
        #expect(throws: RAWDeveloperError.unsupportedNonRAWInput) {
            _ = try developer.develop(dngData: nonRaw.data)
        }
    }
}

@Test func exporterWritesValidHEIFAndJPEGWithExpectedDimensions() throws {
    let exporter = ImageExporter()
    let synthetic = CIImage(color: CIColor(red: 0.4, green: 0.55, blue: 0.7))
        .cropped(to: CGRect(x: 10, y: 20, width: 120, height: 80))

    for format in [ExportFormat.heif, ExportFormat.jpeg] {
        let output = try exporter.exportData(image: synthetic, format: format, quality: 0.9)
        #expect(output.dimensions == PixelDimensions(width: 120, height: 80))
        #expect(output.colorSpaceName == "sRGB")
        #expect(!output.data.isEmpty)

        let source = try #require(CGImageSourceCreateWithData(output.data as CFData, nil))
        #expect(CGImageSourceGetType(source) as String? == format.utTypeIdentifier)

        let props = try #require(
            CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        )
        #expect(props[kCGImagePropertyPixelWidth] as? Int == 120)
        #expect(props[kCGImagePropertyPixelHeight] as? Int == 80)
    }
}

@Test func exporterRejectsInvalidQualityAndEmptyImage() throws {
    let exporter = ImageExporter()
    let synthetic = CIImage(color: .gray).cropped(to: CGRect(x: 0, y: 0, width: 16, height: 16))

    #expect(throws: ImageExporterError.invalidQuality(1.5)) {
        _ = try exporter.exportData(image: synthetic, quality: 1.5)
    }
    #expect(throws: ImageExporterError.invalidExtent) {
        _ = try exporter.exportData(image: CIImage.empty())
    }
}

@Test func exporterPreservesOriginalDNGBytesAndWritesExports() throws {
    let exporter = ImageExporter()
    let tempDir = FileManager.default.temporaryDirectory
        .appendingPathComponent("natural-camera-test-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: tempDir) }

    let dngSample = Data([0x49, 0x49, 0x2A, 0x00, 0x08, 0x00, 0x00, 0x00])
    let dngURL = tempDir.appendingPathComponent("sample.dng")
    try exporter.writeOriginalDNG(dngSample, to: dngURL)
    #expect(try Data(contentsOf: dngURL) == dngSample)

    let synthetic = CIImage(color: .blue).cropped(to: CGRect(x: 0, y: 0, width: 32, height: 24))
    let heif = try exporter.exportData(image: synthetic, format: .heif)
    let heifURL = tempDir.appendingPathComponent("export.\(heif.format.fileExtension)")
    try exporter.writeExport(heif, to: heifURL)
    #expect(try Data(contentsOf: heifURL) == heif.data)
}

@Test func diagnosticRunDefaultsUnverifiedHardwareFields() throws {
    let run = DiagnosticRun(timestampISO8601: "2026-11-30T09:00:00Z", requestedMode: .natural12)
    #expect(run.deviceModel == DiagnosticRun.unverifiedLabel)
    #expect(run.osVersion == DiagnosticRun.unverifiedLabel)
    #expect(run.maxPhotoDimensions == nil)

    let data = try JSONEncoder().encode(run)
    let decoded = try JSONDecoder().decode(DiagnosticRun.self, from: data)
    #expect(decoded == run)
}
