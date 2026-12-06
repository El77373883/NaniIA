import SwiftUI

@main
struct NANIApp: App {
    @StateObject private var chat = ChatViewModel()
    @StateObject private var memory = MemoryViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(chat)
                .environmentObject(memory)
                .environmentObject(AuthStore.shared)
                .preferredColorScheme(.light)
        }
    }
}
