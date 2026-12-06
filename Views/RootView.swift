import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            ChatView()
                .tabItem { Label("Chat", systemImage: "message") }
            MemoryView()
                .tabItem { Label("Memoria", systemImage: "brain.head.profile") }
            TeachView()
                .tabItem { Label("Enseñar", systemImage: "graduationcap") }
            SettingsView()
                .tabItem { Label("Ajustes", systemImage: "gearshape") }
        }
        .tint(Color.naniAccent)
    }
}

extension Color {
    static let naniBackground = Color.white
    static let naniPanel = Color(red: 0.945, green: 0.949, blue: 0.965)
    static let naniAccent = Color(red: 0.36, green: 0.28, blue: 0.90)
    static let naniBorder = Color.black.opacity(0.07)
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
