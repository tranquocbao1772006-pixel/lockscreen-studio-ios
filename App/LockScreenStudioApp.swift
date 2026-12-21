import SwiftUI

@main
struct LockScreenStudioApp: App {
    @StateObject private var store = SharedStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
