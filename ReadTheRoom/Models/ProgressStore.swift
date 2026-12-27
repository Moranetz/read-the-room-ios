import Foundation
import Observation

@Observable
final class ProgressStore {
    private enum Key {
        static let snapshot = "rtr.progress.snapshot"
    }

    private struct Snapshot: Codable {
        var totalXP: Int
        var completedScenarioIDs: [String]
        var bestScenarioTotals: [String: Int]
    }

    private let defaults: UserDefaults

    private(set) var totalXP: Int
    private(set) var completedScenarioIDs: Set<String>
    private(set) var bestScenarioTotals: [String: Int]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        guard
            let data = defaults.data(forKey: Key.snapshot),
            let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data)
        else {
            totalXP = 0
            completedScenarioIDs = []
            bestScenarioTotals = [:]
            return
        }

        totalXP = snapshot.totalXP
        completedScenarioIDs = Set(snapshot.completedScenarioIDs)
        bestScenarioTotals = snapshot.bestScenarioTotals
    }

    var completedScenarios: Set<String> {
        completedScenarioIDs
    }

    func bestScore(for scenarioID: String) -> Int {
        bestScenarioTotals[scenarioID, default: 0]
    }

    /// Nil until the chapter has been finished once.
    func bestScoreIfPlayed(for scenarioID: String) -> Int? {
        completedScenarioIDs.contains(scenarioID) ? bestScore(for: scenarioID) : nil
    }

    @discardableResult
    func recordCompletion(for scenarioID: String, scores: SkillScores) -> Int {
        let previousBest = bestScenarioTotals[scenarioID, default: 0]
        let newBest = max(previousBest, scores.total)
        let awardedXP = max(0, newBest - previousBest)

        bestScenarioTotals[scenarioID] = newBest
        completedScenarioIDs.insert(scenarioID)
        totalXP += awardedXP
        persist()

        return awardedXP
    }

    private func persist() {
        let snapshot = Snapshot(
            totalXP: totalXP,
            completedScenarioIDs: Array(completedScenarioIDs).sorted(),
            bestScenarioTotals: bestScenarioTotals
        )

        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: Key.snapshot)
    }
}
