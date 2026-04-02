import AVFoundation
import Observation
import SwiftUI

@MainActor
@Observable
final class RTRAudioDirector {
    var settings: AudioSettings
    private(set) var currentScene: AudioScene = .launch
    private(set) var missingAssets = Set<String>()
    private(set) var isExternalAudioActive = false

    @ObservationIgnored
    private let session = AVAudioSession.sharedInstance()

    @ObservationIgnored
    private var bedPlayer: AVAudioPlayer?

    @ObservationIgnored
    private var oneShotPlayers: [AVAudioPlayer] = []

    @ObservationIgnored
    private var notificationTokens: [NSObjectProtocol] = []

    private var inboxLift: Float = 0

    private let musicCatalog: [AudioScene: (name: String, ext: String, volume: Float, loops: Int)] = [
        .inbox: ("inbox_hum_loop_v1", "m4a", 0.24, -1),
        .chat: ("chat_tension_loop_v1", "m4a", 0.20, -1),
        .results: ("chapter_clear_release_v1", "m4a", 0.30, 0)
    ]

    private let sfxCatalog: [SoundEffect: (name: String, ext: String, volume: Float)] = [
        .launchShimmer: ("launch_shimmer_01", "caf", 0.42),
        .threadOpen: ("thread_open_01", "caf", 0.56),
        .threadClose: ("thread_close_01", "caf", 0.48),
        .messageReveal: ("message_reveal_01", "caf", 0.30),
        .fragmentSelect: ("fragment_select_01", "caf", 0.34),
        .fragmentCommitOpen: ("fragment_commit_open_01", "caf", 0.44),
        .fragmentCommitBuild: ("fragment_commit_build_01", "caf", 0.46),
        .fragmentCommitClose: ("fragment_commit_close_01", "caf", 0.48),
        .scoreTick: ("score_tick_01", "caf", 0.34),
        .comboGain: ("combo_gain_01", "caf", 0.54),
        .xpGain: ("xp_gain_01", "caf", 0.48),
        .scenarioWin: ("scenario_win_01", "caf", 0.60),
        .scenarioLossSoft: ("scenario_loss_soft_01", "caf", 0.52)
    ]

    init(settings: AudioSettings = AudioSettings()) {
        self.settings = settings
    }

    deinit {
        for token in notificationTokens {
            NotificationCenter.default.removeObserver(token)
        }
    }

    var musicEnabled: Bool { settings.musicEnabled }
    var sfxEnabled: Bool { settings.sfxEnabled }
    var respectsExternalAudio: Bool { settings.respectsExternalAudio }

    func start() {
        configureAudioSessionIfNeeded()
        installAudioObserversIfNeeded()
        refreshExternalAudioState()
        currentScene = .launch
        play(.launchShimmer)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.transition(to: .inbox, fadeDuration: 0.6)
        }
    }

    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            configureAudioSessionIfNeeded()
            refreshExternalAudioState()
            transition(to: currentScene, fadeDuration: 0.25)
        case .background, .inactive:
            trimFinishedPlayers()
        @unknown default:
            break
        }
    }

    func transition(to scene: AudioScene, fadeDuration: TimeInterval = 0.4, inboxLift: Float? = nil) {
        currentScene = scene
        if let inboxLift {
            self.inboxLift = min(max(inboxLift, 0), 1)
        }

        guard settings.musicEnabled else {
            stopMusic(fadeDuration: fadeDuration)
            return
        }

        refreshExternalAudioState()
        guard shouldPlayAppAudio else {
            stopMusic(fadeDuration: fadeDuration)
            return
        }

        guard let cue = musicCatalog[scene] else {
            stopMusic(fadeDuration: fadeDuration)
            return
        }

        let targetVolume = adjustedVolume(for: scene, base: cue.volume)
        playBed(named: cue.name, ext: cue.ext, loops: cue.loops, targetVolume: targetVolume, fadeDuration: fadeDuration)
    }

    func toggleMusic() {
        settings.musicEnabled.toggle()
        settings.persist()
        if settings.musicEnabled {
            transition(to: currentScene, fadeDuration: 0.25)
        } else {
            stopMusic(fadeDuration: 0.25)
        }
    }

    func toggleSFX() {
        settings.sfxEnabled.toggle()
        settings.persist()
    }

    func play(_ effect: SoundEffect) {
        guard settings.sfxEnabled else { return }
        refreshExternalAudioState()
        guard shouldPlayAppAudio else { return }
        guard let spec = sfxCatalog[effect] else { return }
        guard let player = playerForOneShot(named: spec.name, ext: spec.ext) else { return }

        player.stop()
        player.currentTime = 0
        player.volume = spec.volume
        player.numberOfLoops = 0
        player.prepareToPlay()
        player.play()
    }

    func playCommit(for step: ResponseStep) {
        switch step {
        case .opening:
            play(.fragmentCommitOpen)
        case .middle:
            play(.fragmentCommitBuild)
        case .ending:
            play(.fragmentCommitClose)
        }
    }

    func duckMusicForReveal() {
        guard let bedPlayer else { return }
        let restingVolume = adjustedVolume(for: currentScene, base: musicCatalog[currentScene]?.volume ?? bedPlayer.volume)
        bedPlayer.setVolume(max(restingVolume * 0.42, 0.04), fadeDuration: 0.12)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
            guard let self, self.bedPlayer === bedPlayer, self.settings.musicEnabled, self.shouldPlayAppAudio else { return }
            bedPlayer.setVolume(restingVolume, fadeDuration: 0.24)
        }
    }

    func playResults(scores: SkillScores) {
        duckMusicForReveal()
        play(scores.total >= 0 ? .scenarioWin : .scenarioLossSoft)
        transition(to: .results, fadeDuration: 0.22)
    }

    private var shouldPlayAppAudio: Bool {
        !(settings.respectsExternalAudio && isExternalAudioActive)
    }

    private func adjustedVolume(for scene: AudioScene, base: Float) -> Float {
        if scene == .inbox {
            return min(base + (0.05 * inboxLift), 0.34)
        }
        return base
    }

    private func configureAudioSessionIfNeeded() {
        do {
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            #if DEBUG
            print("RTRAudioDirector: audio session setup failed: \(error.localizedDescription)")
            #endif
        }
    }

    private func installAudioObserversIfNeeded() {
        guard notificationTokens.isEmpty else { return }
        let center = NotificationCenter.default

        notificationTokens.append(
            center.addObserver(forName: AVAudioSession.interruptionNotification, object: session, queue: .main) { [weak self] _ in
                self?.refreshExternalAudioState()
                self?.transition(to: self?.currentScene ?? .silent, fadeDuration: 0.2)
            }
        )

        notificationTokens.append(
            center.addObserver(forName: AVAudioSession.routeChangeNotification, object: session, queue: .main) { [weak self] _ in
                self?.refreshExternalAudioState()
                self?.transition(to: self?.currentScene ?? .silent, fadeDuration: 0.2)
            }
        )
    }

    private func refreshExternalAudioState() {
        isExternalAudioActive = session.isOtherAudioPlaying || session.secondaryAudioShouldBeSilencedHint
    }

    private func playBed(named name: String, ext: String, loops: Int, targetVolume: Float, fadeDuration: TimeInterval) {
        guard let player = makePlayer(named: name, ext: ext) else { return }

        if let current = bedPlayer, current.url == player.url {
            if !current.isPlaying {
                current.play()
            }
            current.numberOfLoops = loops
            current.setVolume(targetVolume, fadeDuration: fadeDuration)
            return
        }

        if let current = bedPlayer {
            let retiring = current
            current.setVolume(0, fadeDuration: fadeDuration)
            DispatchQueue.main.asyncAfter(deadline: .now() + fadeDuration + 0.05) {
                retiring.stop()
            }
        }

        player.numberOfLoops = loops
        player.volume = 0
        player.prepareToPlay()
        player.play()
        player.setVolume(targetVolume, fadeDuration: fadeDuration)
        bedPlayer = player
    }

    private func stopMusic(fadeDuration: TimeInterval) {
        guard let current = bedPlayer else { return }
        current.setVolume(0, fadeDuration: fadeDuration)
        DispatchQueue.main.asyncAfter(deadline: .now() + fadeDuration + 0.05) { [weak self] in
            current.stop()
            if self?.bedPlayer === current {
                self?.bedPlayer = nil
            }
        }
    }

    private func playerForOneShot(named name: String, ext: String) -> AVAudioPlayer? {
        trimFinishedPlayers()

        if let idle = oneShotPlayers.first(where: { !$0.isPlaying }) {
            guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
                missingAssets.insert("\(name).\(ext)")
                return nil
            }

            do {
                let refreshed = try AVAudioPlayer(contentsOf: url)
                if let index = oneShotPlayers.firstIndex(of: idle) {
                    oneShotPlayers[index] = refreshed
                    return refreshed
                }
            } catch {
                #if DEBUG
                print("RTRAudioDirector: failed to reload one-shot \(name).\(ext): \(error.localizedDescription)")
                #endif
            }
        }

        guard let fresh = makePlayer(named: name, ext: ext) else { return nil }
        oneShotPlayers.append(fresh)
        return fresh
    }

    private func trimFinishedPlayers() {
        oneShotPlayers.removeAll { !$0.isPlaying && $0.currentTime > 0 }
    }

    private func makePlayer(named name: String, ext: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
            missingAssets.insert("\(name).\(ext)")
            return nil
        }

        do {
            return try AVAudioPlayer(contentsOf: url)
        } catch {
            #if DEBUG
            print("RTRAudioDirector: failed to load \(name).\(ext): \(error.localizedDescription)")
            #endif
            return nil
        }
    }
}
