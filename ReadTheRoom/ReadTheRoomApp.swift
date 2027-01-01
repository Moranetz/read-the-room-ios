import SwiftUI
import Combine

@main
struct ReadTheRoomApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var audioDirector = RTRAudioDirector()

    init() {
        // Review managed by play-time tracker
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(audioDirector)
                .preferredColorScheme(.light)
                .task {
                    audioDirector.start()
                }
                .onChange(of: scenePhase) { _, phase in
                    audioDirector.handleScenePhase(phase)
                }
                .onReceive(Timer.publish(every: 10, on: .main, in: .common).autoconnect()) { _ in
                    ReviewManager.shared.addPlayTime(10)
                }
        }
    }
}
