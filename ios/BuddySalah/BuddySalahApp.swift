import SwiftUI

@main
struct BuddySalahApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        WindowGroup {
            TodayView()
                .environmentObject(state)
        }
    }
}
