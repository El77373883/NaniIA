import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var memory: MemoryViewModel
    @AppStorage("userName") private var userName = ""
    @State private var showLogin = false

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

                Section {
                    TextField("Tu nombre", text: $userName)
                        .textInputAutocapitalization(.words)
                } header: {
                    Text("Perfil")
                } footer: {
                    Text("NANI usa este nombre cuando una respuesta tiene {nombre}.")
                }
                .listRowBackground(Color.naniPanel)

                Section("Aplicación") {
                    LabeledContent("Versión", value: "0.1.0")
                    LabeledContent("Modo", value: auth.isAdmin ? "Administrador" : "Usuario")
                    LabeledContent("Memoria", value: "En tu servidor")
                }
                .listRowBackground(Color.naniPanel)

                Section("Próximamente") {
                    Label("Entrenamiento del modelo propio", systemImage: "graduationcap")
                }
                .listRowBackground(Color.naniPanel)

                Section {
                    if auth.isAdmin {
                        Button("Cerrar sesión de administrador", role: .destructive) {
                            auth.lock()
                            memory.reset()
                        }
                    } else {
                        Button("Entrar como administrador") { showLogin = true }
                    }
                }
                .listRowBackground(Color.naniPanel)
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color.naniBackground)
            .navigationTitle("Ajustes")
            .sheet(isPresented: $showLogin, onDismiss: {
                Task { await memory.refresh() }
            }) {
                AdminLoginView()
            }
        }
    }
}
