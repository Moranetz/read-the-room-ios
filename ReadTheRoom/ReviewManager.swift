import StoreKit
import SwiftUI

// MARK: - App Store Review Manager

enum ReviewManager {
    private static let completedCountKey = "rtr_completed_scenario_count"
    private static let lastReviewedVersionKey = "rtr_last_reviewed_version"
    private static let sessionCountKey = "rtr_session_count"

    /// Call on each app launch to track sessions
    static func recordSession() {
        let count = UserDefaults.standard.integer(forKey: sessionCountKey)
        UserDefaults.standard.set(count + 1, forKey: sessionCountKey)
    }

    /// Call after completing a scenario with a positive outcome (total score > 0)
    static func recordCompletionAndRequestReviewIfNeeded(totalScore: Int) {
        guard totalScore > 0 else { return }

        let count = UserDefaults.standard.integer(forKey: completedCountKey) + 1
        UserDefaults.standard.set(count, forKey: completedCountKey)

        // Only prompt after 3rd positive completion
        guard count >= 3 else { return }

        // Only once per app version
        let currentVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let lastReviewedVersion = UserDefaults.standard.string(forKey: lastReviewedVersionKey)
        guard lastReviewedVersion != currentVersion else { return }

        // Require at least 2 sessions
        let sessions = UserDefaults.standard.integer(forKey: sessionCountKey)
        guard sessions >= 2 else { return }

        // Mark this version as reviewed
        UserDefaults.standard.set(currentVersion, forKey: lastReviewedVersionKey)

        // 2-second delay before showing
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            if let windowScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }) {
                SKStoreReviewController.requestReview(in: windowScene)
            }
        }
    }
}
