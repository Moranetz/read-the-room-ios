import SwiftUI

@main
struct ReadTheRoomApp: App {
    init() {
        ReviewManager.recordSession()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
