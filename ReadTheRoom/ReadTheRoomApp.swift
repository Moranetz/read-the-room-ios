import SwiftUI
import Combine

@main
struct ReadTheRoomApp: App {
    init() {
        // Review managed by play-time tracker
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .onReceive(Timer.publish(every: 10, on: .main, in: .common).autoconnect()) { _ in
                    ReviewManager.shared.addPlayTime(10)
                }
        }
    }
}
