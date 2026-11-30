import Foundation

/// Versioned rendering preset for deterministic Bayer RAW development.
public struct NaturalPreset: Codable, Equatable, Sendable {
    public let id: String
    public let version: Int
    public let exposureEV: Float
    public let neutralTemperature: Float?
    public let neutralTint: Float?
    public let boostAmount: Float
    public let boostShadowAmount: Float
    public let localToneMapAmount: Float?
    public let contrastAmount: Float?
    public let saturation: Float
    public let luminanceNoiseReduction: Float
    public let colorNoiseReduction: Float
    public let sharpness: Float

    public init(
        id: String,
        version: Int,
        exposureEV: Float,
        neutralTemperature: Float? = nil,
        neutralTint: Float? = nil,
        boostAmount: Float,
        boostShadowAmount: Float,
        localToneMapAmount: Float? = nil,
        contrastAmount: Float? = nil,
        saturation: Float,
        luminanceNoiseReduction: Float,
        colorNoiseReduction: Float,
        sharpness: Float
    ) {
        self.id = id
        self.version = version
        self.exposureEV = exposureEV
        self.neutralTemperature = neutralTemperature
        self.neutralTint = neutralTint
        self.boostAmount = boostAmount
        self.boostShadowAmount = boostShadowAmount
        self.localToneMapAmount = localToneMapAmount
        self.contrastAmount = contrastAmount
        self.saturation = saturation
        self.luminanceNoiseReduction = luminanceNoiseReduction
        self.colorNoiseReduction = colorNoiseReduction
        self.sharpness = sharpness
    }

    /// Initial fixed P0 preset aimed at restrained saturation, gentle highlights, and low sharpening.
    public static let naturalV1 = NaturalPreset(
        id: "natural",
        version: 1,
        exposureEV: 0.0,
        neutralTemperature: nil,
        neutralTint: nil,
        boostAmount: 0.75,
        boostShadowAmount: 0.95,
        localToneMapAmount: 0.15,
        contrastAmount: 0.25,
        saturation: 0.92,
        luminanceNoiseReduction: 0.15,
        colorNoiseReduction: 0.45,
        sharpness: 0.15
    )
}
