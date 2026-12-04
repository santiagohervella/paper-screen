import Foundation

@MainActor
final class Settings {
    private let defaults = UserDefaults.standard

    var isEnabled: Bool {
        get { defaults.object(forKey: "enabled") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "enabled") }
    }

    var hasLaunchedBefore: Bool {
        get { defaults.bool(forKey: "hasLaunchedBefore") }
        set { defaults.set(newValue, forKey: "hasLaunchedBefore") }
    }

    var texture: Texture {
        get { Texture.named(defaults.string(forKey: "texture") ?? Texture.all[0].id) }
        set { defaults.set(newValue.id, forKey: "texture") }
    }

    func intensity(of texture: Texture, in appearance: Appearance) -> Double {
        let stored = defaults.object(forKey: intensityKey(texture, appearance)) as? Double
        let value = stored ?? texture.variant(for: appearance).defaultIntensity
        return min(max(value, texture.intensityRange.lowerBound), texture.intensityRange.upperBound)
    }

    func setIntensity(_ value: Double, of texture: Texture, in appearance: Appearance) {
        defaults.set(value, forKey: intensityKey(texture, appearance))
    }

    private func intensityKey(_ texture: Texture, _ appearance: Appearance) -> String {
        "intensity.\(texture.id).\(appearance.rawValue)"
    }
}
