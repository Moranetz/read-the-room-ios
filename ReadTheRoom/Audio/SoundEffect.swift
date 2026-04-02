import Foundation

enum SoundEffect: String, CaseIterable {
    case launchShimmer = "launch_shimmer"
    case threadOpen = "thread_open"
    case threadClose = "thread_close"
    case messageReveal = "message_reveal"
    case fragmentSelect = "fragment_select"
    case fragmentCommitOpen = "fragment_commit_open"
    case fragmentCommitBuild = "fragment_commit_build"
    case fragmentCommitClose = "fragment_commit_close"
    case scoreTick = "score_tick"
    case comboGain = "combo_gain"
    case xpGain = "xp_gain"
    case scenarioWin = "scenario_win"
    case scenarioLossSoft = "scenario_loss_soft"
}
