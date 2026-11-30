import Foundation
import NaturalCameraCore

@main
struct NaturalRenderCLI {
    static func main() throws {
        let args = Array(CommandLine.arguments.dropFirst())
        guard let inputPath = args.first else {
            fputs("Usage: natural-render <input.dng> [output_dir]\n", stderr)
            Foundation.exit(2)
        }

        let inputURL = URL(fileURLWithPath: inputPath)
        let outputDir = URL(
            fileURLWithPath: args.count > 1 ? args[1] : "render-output",
            isDirectory: true
        )
        try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

        let developer = RAWDeveloper()
        let exporter = ImageExporter()

        for (label, preset) in [("natural_v1", NaturalPreset.naturalV1), ("natural_v2", NaturalPreset.naturalV2)] {
            let start = ContinuousClock.now
            let developed = try developer.develop(dngURL: inputURL, preset: preset)
            let heif = try exporter.exportData(image: developed.image, format: .heif)
            let jpeg = try exporter.exportData(image: developed.image, format: .jpeg)
            let elapsed = start.duration(to: .now)

            try exporter.writeExport(heif, to: outputDir.appendingPathComponent("\(label).heic"))
            try exporter.writeExport(jpeg, to: outputDir.appendingPathComponent("\(label).jpg"))

            print(
                "\(label): native=\(developed.metadata.nativeSize.width)x\(developed.metadata.nativeSize.height)",
                "out=\(heif.dimensions.width)x\(heif.dimensions.height)",
                "orient=\(developed.metadata.exifOrientation)",
                "heic=\(heif.data.count)B jpg=\(jpeg.data.count)B time=\(elapsed)"
            )
        }
    }
}
