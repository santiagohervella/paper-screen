import CoreGraphics

enum Appearance: String {
    case light
    case dark
}

struct TextureLayer {
    enum Fit {
        case tile(CGSize)
        case cover
    }

    let image: String
    let fit: Fit
    let blend: CGBlendMode

    static func tile(_ image: String, _ side: CGFloat, blend: CGBlendMode = .normal) -> TextureLayer {
        TextureLayer(image: image, fit: .tile(CGSize(width: side, height: side)), blend: blend)
    }

    static func cover(_ image: String) -> TextureLayer {
        TextureLayer(image: image, fit: .cover, blend: .normal)
    }
}

struct TextureVariant {
    let background: CGColor?
    let layers: [TextureLayer]
    let defaultIntensity: Double
    let boost: Double

    init(background: CGColor? = nil, layers: [TextureLayer], defaultIntensity: Double, boost: Double = 1) {
        self.background = background
        self.layers = layers
        self.defaultIntensity = defaultIntensity
        self.boost = boost
    }
}

struct Texture: Identifiable {
    let id: String
    let name: String
    let intensityRange: ClosedRange<Double>
    let light: TextureVariant
    let dark: TextureVariant

    func variant(for appearance: Appearance) -> TextureVariant {
        appearance == .light ? light : dark
    }
}

private func rgb(_ hex: UInt32) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: 1
    )
}

private let cream = rgb(0xFAF7F2)
private let standardRange = 0.05...0.4

extension Texture {
    static let all: [Texture] = [
        Texture(
            id: "classic-matte",
            name: "Classic Matte",
            intensityRange: standardRange,
            light: TextureVariant(background: cream, layers: [.tile("classic-matte-grain", 500)], defaultIntensity: 0.2),
            dark: TextureVariant(background: cream, layers: [.tile("classic-matte-grain", 500)], defaultIntensity: 0.2)
        ),
        Texture(
            id: "whisper-weave",
            name: "Whisper Weave",
            intensityRange: standardRange,
            light: TextureVariant(background: cream, layers: [.tile("whisper-weave", 1000)], defaultIntensity: 0.4),
            dark: TextureVariant(background: cream, layers: [.tile("whisper-weave", 1000)], defaultIntensity: 0.4)
        ),
        Texture(
            id: "sunbaked-parchment",
            name: "Sunbaked Parchment",
            intensityRange: standardRange,
            light: TextureVariant(background: rgb(0xEAD5A6), layers: [.cover("sunbaked-parchment-light")], defaultIntensity: 0.4),
            dark: TextureVariant(layers: [.cover("sunbaked-parchment-dark")], defaultIntensity: 0.4)
        ),
        Texture(
            id: "saddle-linen",
            name: "Saddle Linen",
            intensityRange: standardRange,
            light: TextureVariant(layers: [.tile("saddle-linen-light", 500)], defaultIntensity: 0.4, boost: 2),
            dark: TextureVariant(layers: [.tile("saddle-linen-dark", 500)], defaultIntensity: 0.35, boost: 2.5)
        ),
        Texture(
            id: "painter-press",
            name: "Painter's Press",
            intensityRange: standardRange,
            light: TextureVariant(layers: [.tile("painter-press-light", 600)], defaultIntensity: 0.1),
            dark: TextureVariant(layers: [.tile("painter-press-dark", 600)], defaultIntensity: 0.1)
        ),
        Texture(
            id: "mulberry-veil",
            name: "Mulberry Veil",
            intensityRange: standardRange,
            light: TextureVariant(
                background: rgb(0xF6F1E2),
                layers: [
                    .tile("mulberry-veil-streaks", 900, blend: .multiply),
                    .tile("mulberry-veil-fibers", 500, blend: .multiply),
                ],
                defaultIntensity: 0.2
            ),
            dark: TextureVariant(
                background: rgb(0x1E1B12),
                layers: [
                    .tile("mulberry-veil-streaks", 900, blend: .screen),
                    .tile("mulberry-veil-fibers", 500, blend: .screen),
                ],
                defaultIntensity: 0.16
            )
        ),
        Texture(
            id: "vellum-mist",
            name: "Vellum Mist",
            intensityRange: standardRange,
            light: TextureVariant(layers: [.tile("vellum-mist-light", 800)], defaultIntensity: 0.4, boost: 2),
            dark: TextureVariant(layers: [.tile("vellum-mist-dark", 800)], defaultIntensity: 0.25, boost: 2)
        ),
        Texture(
            id: "monastic-felt",
            name: "Monastic Felt",
            intensityRange: 0.05...0.25,
            light: TextureVariant(layers: [.tile("monastic-felt-light", 400)], defaultIntensity: 0.2),
            dark: TextureVariant(layers: [.tile("monastic-felt-dark", 400)], defaultIntensity: 0.2)
        ),
        Texture(
            id: "carbon-ledger",
            name: "Carbon Ledger",
            intensityRange: 0.05...0.5,
            light: TextureVariant(layers: [.tile("carbon-ledger-light", 500)], defaultIntensity: 0.32),
            dark: TextureVariant(layers: [.tile("carbon-ledger-dark", 500)], defaultIntensity: 0.25)
        ),
        Texture(
            id: "pool-caustics",
            name: "Pool Caustics",
            intensityRange: standardRange,
            light: TextureVariant(background: rgb(0x7CC8D8), layers: [.cover("pool-caustics-light")], defaultIntensity: 0.2),
            dark: TextureVariant(background: rgb(0x0B3A44), layers: [.cover("pool-caustics-dark")], defaultIntensity: 0.3)
        ),
    ]

    static func named(_ id: String) -> Texture {
        all.first { $0.id == id } ?? all[0]
    }
}
