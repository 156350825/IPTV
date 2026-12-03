import SwiftUI

@main
struct IPTVPlayerApp: App {
    @StateObject private var store = ChannelStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
