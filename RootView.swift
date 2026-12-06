import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            ChatView()
                .tabItem { Label("Chat", systemImage: "bubble.left.and.bubble.right") }
            MemoryView()
                .tabItem { Label("Memoria", systemImage: "brain.head.profile") }
            TeachView()
                .tabItem { Label("Enseñar", systemImage: "plus.circle") }
            SettingsView()
                .tabItem { Label("Ajustes", systemImage: "slider.horizontal.3") }
        }
        .tint(Color.naniAccent)
        .background(Color.naniBackground)
    }
}

extension Color {
    static let naniBackground = Color(red: 0.035, green: 0.035, blue: 0.045)
    static let naniPanel = Color(red: 0.085, green: 0.085, blue: 0.105)
    static let naniAccent = Color(red: 0.66, green: 0.48, blue: 1.0)
}
