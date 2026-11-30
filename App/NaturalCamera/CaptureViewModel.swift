import Foundation
import NaturalCameraCore
import SwiftUI
import UIKit

public struct ProcessedShot: Sendable {
    public let exportedImage: UIImage
    public let exportURL: URL
    public let originalDNGURL: URL?
    public let diagnosticsURL: URL
    public let diagnostics: DiagnosticRun
    public let format: ExportFormat
}

@MainActor
@Observable
public final class CaptureViewModel {
    public let captureService = CaptureService()
    public var selectedFormat: ExportFormat = .heif
    public var keepOriginalDNG: Bool = true
    public var isProcessing = false
    public var captureErrorMessage: String?
    public var processingErrorMessage: String?
    public var latestShot: ProcessedShot?

    private var lastDNGData: Data?
    private var lastDNGTimestamp: String?
    private let preset = NaturalPreset.naturalV2

    public init() {}

    public func onAppear() async {
        await captureService.prepareSession()
        captureErrorMessage = captureService.setupError?.errorDescription
    }

    public func captureAndDevelop() async {
        guard !isProcessing else { return }
        captureErrorMessage = nil
        processingErrorMessage = nil
        isProcessing = true
        defer { isProcessing = false }

        let payload: CapturedRAWPayload
        do {
            payload = try await captureService.captureBayerRAW()
        } catch {
            captureErrorMessage = error.localizedDescription
            return
        }

        lastDNGData = payload.dngData
        lastDNGTimestamp = payload.timestampISO8601
        await developAndSave(
            dngData: payload.dngData,
            timestampISO8601: payload.timestampISO8601,
            capturedExposureTime: payload.exposureTimeSeconds,
            capturedISO: payload.isoSpeed
        )
    }

    public func redevelopCurrentDNG() async {
        guard !isProcessing, let dngData = lastDNGData else { return }
        processingErrorMessage = nil
        isProcessing = true
        defer { isProcessing = false }

        let timestamp = lastDNGTimestamp ?? ISO8601DateFormatter().string(from: Date())
        await developAndSave(
            dngData: dngData,
            timestampISO8601: timestamp,
            capturedExposureTime: nil,
            capturedISO: nil
        )
    }

    public func importAndDevelopDNG(from url: URL) async {
        guard !isProcessing else { return }
        captureErrorMessage = nil
        processingErrorMessage = nil
        isProcessing = true
        defer { isProcessing = false }

        let hasAccess = url.startAccessingSecurityScopedResource()
        defer {
            if hasAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        do {
            let dngData = try Data(contentsOf: url)
            let timestamp = ISO8601DateFormatter().string(from: Date())
            lastDNGData = dngData
            lastDNGTimestamp = timestamp
            await developAndSave(
                dngData: dngData,
                timestampISO8601: timestamp,
                capturedExposureTime: nil,
                capturedISO: nil
            )
        } catch {
            processingErrorMessage = "DNG-Import fehlgeschlagen: \(error.localizedDescription)"
        }
    }

    public var canRedevelopLastDNG: Bool {
        lastDNGData != nil && !isProcessing
    }

    private func developAndSave(
        dngData: Data,
        timestampISO8601: String,
        capturedExposureTime: Double?,
        capturedISO: Double?
    ) async {
        let format = selectedFormat
        let saveDNG = keepOriginalDNG
        let capabilities = captureService.capabilities
        let preset = self.preset

        do {
            let result = try await Task.detached(priority: .userInitiated) {
                let start = ContinuousClock.now
                let developer = RAWDeveloper()
                let exporter = ImageExporter()

                let developed = try developer.develop(dngData: dngData, preset: preset)
                let exportOutput = try exporter.exportData(image: developed.image, format: format)
                let durationMs = Int(
                    (start.duration(to: .now).components.seconds * 1000) +
                    (start.duration(to: .now).components.attoseconds / 1_000_000_000_000_000)
                )

                guard let previewImage = UIImage(data: exportOutput.data) else {
                    throw ImageExporterError.encodingFailed(format)
                }

                let folderName = timestampISO8601
                    .replacingOccurrences(of: ":", with: "-")
                    .replacingOccurrences(of: "+", with: "_")
                let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let shotDir = documents
                    .appendingPathComponent("Captures", isDirectory: true)
                    .appendingPathComponent(folderName, isDirectory: true)
                try FileManager.default.createDirectory(at: shotDir, withIntermediateDirectories: true)

                let exportURL = shotDir.appendingPathComponent("natural_v\(preset.version).\(format.fileExtension)")
                try exporter.writeExport(exportOutput, to: exportURL)

                var dngURL: URL?
                if saveDNG {
                    let targetDNG = shotDir.appendingPathComponent("original.dng")
                    try exporter.writeOriginalDNG(dngData, to: targetDNG)
                    dngURL = targetDNG
                }

                let diagnostics = DiagnosticRun(
                    timestampISO8601: timestampISO8601,
                    deviceModel: developed.metadata.cameraModel ?? capabilities.deviceModel,
                    osVersion: capabilities.osVersion,
                    camera: capabilities.cameraName ?? DiagnosticRun.unverifiedLabel,
                    requestedMode: .natural12,
                    activeConfiguration: capabilities.selectedBayerRawFormat ?? "Offline-DNG",
                    maxPhotoDimensions: capabilities.configuredMaxPhotoDimensions,
                    availableBayerFormats: capabilities.availableBayerRawFormats,
                    maxBracketedCapturePhotoCount: capabilities.cameraName != nil
                        ? capabilities.maxBracketedCapturePhotoCount
                        : nil,
                    inputFileType: "com.adobe.raw-image",
                    inputDimensions: developed.metadata.nativeSize,
                    outputFileType: format.utTypeIdentifier,
                    outputDimensions: exportOutput.dimensions,
                    exposureTimeSeconds: developed.metadata.exposureTimeSeconds ?? capturedExposureTime,
                    isoSpeed: developed.metadata.isoSpeed ?? capturedISO,
                    processingDurationMs: durationMs,
                    inputByteCount: dngData.count,
                    outputByteCount: exportOutput.data.count,
                    fallbackReason: nil
                )

                let diagnosticsURL = shotDir.appendingPathComponent("diagnostics.json")
                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
                let jsonData = try encoder.encode(diagnostics)
                try jsonData.write(to: diagnosticsURL, options: .atomic)

                return ProcessedShot(
                    exportedImage: previewImage,
                    exportURL: exportURL,
                    originalDNGURL: dngURL,
                    diagnosticsURL: diagnosticsURL,
                    diagnostics: diagnostics,
                    format: format
                )
            }.value

            latestShot = result
        } catch {
            processingErrorMessage = "Entwicklung/Export fehlgeschlagen: \(error.localizedDescription)"
        }
    }
}
