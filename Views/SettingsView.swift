import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.naniAccent.opacity(0.18))
                                .frame(width: 58, height: 58)
                            Image(systemName: "sparkles")
                                .font(.system(size: 25))
                                .foregroundStyle(Color.naniAccent)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("NANI IA").font(.headline)
                            Text("Tu inteligencia, tu proyecto.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                    .listRowBackground(Color.naniPanel)
                }

                Section("Aplicación") {
                    LabeledContent("Versión", value: "0.1.0")
                    LabeledContent("Modo", value: "Desarrollo")
                    LabeledContent("Memoria", value: "Local en este iPhone")
                }

                Section("Próximamente") {
                    Label("Conexión segura con Contabo", systemImage: "server.rack")
                    Label("Sincronización de recuerdos", systemImage: "arrow.triangle.2.circlepath")
                    Label("Entrenamiento del modelo propio", systemImage: "graduationcap")
                }
                .listRowBackground(Color.naniPanel)
            }
            .scrollContentBackground(.hidden)
            .background(Color.naniBackground)
            .navigationTitle("Ajustes")
        }
    }
}
