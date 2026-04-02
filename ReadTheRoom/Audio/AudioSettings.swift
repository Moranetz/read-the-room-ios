import Foundation

struct AudioSettings {
    var musicEnabled: Bool = true
    var sfxEnabled: Bool = true
    var respectsExternalAudio: Bool = true

    private enum Key {
        static let musicEnabled = "rtr.audio.musicEnabled"
        static let sfxEnabled = "rtr.audio.sfxEnabled"
        static let respectsExternalAudio = "rtr.audio.respectsExternalAudio"
    }

    init(defaults: UserDefaults = .standard) {
        musicEnabled = defaults.object(forKey: Key.musicEnabled) as? Bool ?? true
        sfxEnabled = defaults.object(forKey: Key.sfxEnabled) as? Bool ?? true
        respectsExternalAudio = defaults.object(forKey: Key.respectsExternalAudio) as? Bool ?? true
    }

    func persist(defaults: UserDefaults = .standard) {
        defaults.set(musicEnabled, forKey: Key.musicEnabled)
        defaults.set(sfxEnabled, forKey: Key.sfxEnabled)
        defaults.set(respectsExternalAudio, forKey: Key.respectsExternalAudio)
    }
}
