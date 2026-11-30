import AVFoundation
import NaturalCameraCore
import Testing
@testable import NaturalCamera

@Test func preferredBayerSelectorNeverFallsBackToNonBayer() {
    let proRawOnly: [OSType] = [0x6C36_3472] // synthetic non-Bayer FourCC
    let selectedNone = CaptureCapabilities.selectPreferredBayerFormat(
        from: proRawOnly,
        isBayer: { _ in false }
    )
    #expect(selectedNone == nil)

    let mixed: [OSType] = [0x6C36_3472, 0x7267_6762]
    let selectedBayer = CaptureCapabilities.selectPreferredBayerFormat(
        from: mixed,
        isBayer: { $0 == 0x7267_6762 }
    )
    #expect(selectedBayer == 0x7267_6762)
    #expect(CaptureCapabilities.fourCCString(0x7267_6762) == "rggb")
}

@Test func p0DimensionsPrefer12MPWhen48MPIsAlsoSupported() {
    let supported = [
        PixelDimensions(width: 4032, height: 3024),
        PixelDimensions(width: 5712, height: 4284),
        PixelDimensions(width: 8064, height: 6048),
    ]
    #expect(CaptureCapabilities.selectP0PhotoDimensions(from: supported) == PixelDimensions(width: 4032, height: 3024))
    #expect(CaptureCapabilities.selectP0PhotoDimensions(from: []) == nil)
}

@Test @MainActor func simulatorCapabilityInspectionReportsUnavailableCameraExplicitly() {
    let snapshot = CaptureCapabilities.inspect(
        device: nil,
        photoOutput: nil,
        configuredDimensions: nil
    )
    #expect(!snapshot.isBayerRawSupported)
    #expect(snapshot.cameraName == nil)
    #expect(snapshot.maxBracketedCapturePhotoCount == 0)
    #expect(!snapshot.notes.isEmpty)
}
