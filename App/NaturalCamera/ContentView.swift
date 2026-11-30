import NaturalCameraCore
import SwiftUI
import UniformTypeIdentifiers

public struct ContentView: View {
    @State private var viewModel = CaptureViewModel()
    @State private var showingDiagnostics = false
    @State private var showingDNGImporter = false

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                topControls

                errorBanner

                previewOrViewfinder
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                if let shot = viewModel.latestShot {
                    exportSummaryBar(for: shot)
                }

                bottomControls
            }
            .padding()
            .navigationTitle("Natural 12")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("DNG laden") {
                        showingDNGImporter = true
                    }
                    .disabled(viewModel.isProcessing)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Diagnose") {
                        showingDiagnostics = true
                    }
                }
            }
            .sheet(isPresented: $showingDiagnostics) {
                DiagnosticsSheet(
                    capabilities: viewModel.captureService.capabilities,
                    lastRun: viewModel.latestShot?.diagnostics
                )
            }
            .fileImporter(
                isPresented: $showingDNGImporter,
                allowedContentTypes: [.rawImage]
            ) { result in
                if case .success(let url) = result {
                    Task { await viewModel.importAndDevelopDNG(from: url) }
                }
            }
            .task {
                await viewModel.onAppear()
            }
        }
    }

    private var topControls: some View {
        HStack {
            Picker("Export", selection: $viewModel.selectedFormat) {
                Text("HEIF").tag(ExportFormat.heif)
                Text("JPEG").tag(ExportFormat.jpeg)
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 160)

            Spacer()

            Toggle("DNG behalten", isOn: $viewModel.keepOriginalDNG)
                .labelsHidden()
            Text("DNG")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var errorBanner: some View {
        if let captureError = viewModel.captureErrorMessage {
            Label(captureError, systemImage: "camera.metering.unknown")
                .font(.caption)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
                .background(.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
        }
        if let processError = viewModel.processingErrorMessage {
            Label(processError, systemImage: "exclamationmark.triangle")
                .font(.caption)
                .foregroundStyle(.orange)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
                .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
        }
    }

    @ViewBuilder
    private var previewOrViewfinder: some View {
        ZStack {
            if let shot = viewModel.latestShot {
                Image(uiImage: shot.exportedImage)
                    .resizable()
                    .scaledToFit()
                    .background(Color.black)
            } else if viewModel.captureService.isSessionRunning {
                CameraPreviewView(session: viewModel.captureService.session)
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "camera.aperture")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("Kein Live-Sucher aktiv")
                        .font(.headline)
                    Text("Auf einem iPhone startet hier der Sucher; im Simulator lässt sich über „DNG laden“ ein echtes DNG entwickeln.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.secondarySystemBackground))
            }

            if viewModel.isProcessing {
                ProgressView("Entwickle Bayer-RAW…")
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func exportSummaryBar(for shot: ProcessedShot) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                if let inputDims = shot.diagnostics.inputDimensions,
                   let outputDims = shot.diagnostics.outputDimensions {
                    Text("In \(inputDims.width)×\(inputDims.height) → Out \(outputDims.width)×\(outputDims.height)")
                        .font(.caption.monospacedDigit())
                }
                if let outBytes = shot.diagnostics.outputByteCount,
                   let ms = shot.diagnostics.processingDurationMs {
                    Text("\(shot.format.rawValue.uppercased()) · \(outBytes / 1024) KB · \(ms) ms")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button("Erneut") {
                Task { await viewModel.redevelopCurrentDNG() }
            }
            .buttonStyle(.bordered)
            .disabled(!viewModel.canRedevelopLastDNG)

            ShareLink(item: shot.exportURL) {
                Image(systemName: "square.and.arrow.up")
            }
            .buttonStyle(.bordered)

            Button("Sucher") {
                viewModel.latestShot = nil
            }
            .buttonStyle(.bordered)
        }
    }

    private var bottomControls: some View {
        Button {
            Task { await viewModel.captureAndDevelop() }
        } label: {
            Label("Auslösen (Bayer RAW)", systemImage: "camera.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .buttonStyle(.borderedProminent)
        .disabled(
            viewModel.isProcessing ||
            !viewModel.captureService.isSessionRunning ||
            !viewModel.captureService.capabilities.isBayerRawSupported
        )
    }
}

private struct DiagnosticsSheet: View {
    let capabilities: CaptureCapabilitiesSnapshot
    let lastRun: DiagnosticRun?

    var body: some View {
        NavigationStack {
            List {
                Section("Gerät & Kamera") {
                    LabeledContent("Gerät", value: capabilities.deviceModel)
                    LabeledContent("iOS", value: capabilities.osVersion)
                    LabeledContent("Kamera", value: capabilities.cameraName ?? DiagnosticRun.unverifiedLabel)
                    LabeledContent("maxBracketedCapturePhotoCount", value: "\(capabilities.maxBracketedCapturePhotoCount)")
                    LabeledContent(
                        "Konfig. maxPhotoDimensions",
                        value: capabilities.configuredMaxPhotoDimensions.map { "\($0.width)×\($0.height)" }
                            ?? DiagnosticRun.unverifiedLabel
                    )
                    LabeledContent(
                        "Bayer-Formate",
                        value: capabilities.availableBayerRawFormats.isEmpty
                            ? "keine"
                            : capabilities.availableBayerRawFormats.joined(separator: ", ")
                    )
                    LabeledContent(
                        "ProRAW-Formate",
                        value: capabilities.availableProRawFormats.isEmpty
                            ? "keine"
                            : capabilities.availableProRawFormats.joined(separator: ", ")
                    )
                }

                if !capabilities.supportedMaxPhotoDimensions.isEmpty {
                    Section("Unterstützte maxPhotoDimensions") {
                        ForEach(capabilities.supportedMaxPhotoDimensions.indices, id: \.self) { idx in
                            let dims = capabilities.supportedMaxPhotoDimensions[idx]
                            Text("\(dims.width) × \(dims.height)")
                                .font(.body.monospacedDigit())
                        }
                    }
                }

                if let lastRun {
                    Section("Letzter Lauf") {
                        LabeledContent("Modus", value: lastRun.requestedMode.rawValue)
                        LabeledContent("Eingang", value: lastRun.inputDimensions.map { "\($0.width)×\($0.height)" } ?? "-")
                        LabeledContent("Ausgang", value: lastRun.outputDimensions.map { "\($0.width)×\($0.height)" } ?? "-")
                        LabeledContent("Ausgabetyp", value: lastRun.outputFileType ?? "-")
                        LabeledContent("Laufzeit", value: lastRun.processingDurationMs.map { "\($0) ms" } ?? "-")
                    }
                }

                if !capabilities.notes.isEmpty {
                    Section("Hinweise") {
                        ForEach(capabilities.notes, id: \.self) { note in
                            Text(note)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Diagnose")
        }
    }
}
