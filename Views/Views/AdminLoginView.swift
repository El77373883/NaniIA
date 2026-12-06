import SwiftUI

struct AdminLoginView: View {
    @EnvironmentObject private var auth: AuthStore
    @Environment(\.dismiss) private var dismiss
    @State private var key = ""
    @State private var checking = false
    @State private var failed = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("Clave de administrador", text: $key)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } footer: {
                    if failed {
                        Text("Clave incorrecta o sin conexión.")
                            .foregroundStyle(.red)
                    }
                }
                Section {
                    Button {
                        Task { await submit() }
                    } label: {
                        if checking {
                            ProgressView().frame(maxWidth: .infinity)
                        } else {
                            Text("Entrar").frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(key.isEmpty || checking)
                }
            }
            .navigationTitle("Administrador")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }

    private func submit() async {
        checking = true
        failed = false
        let ok = await auth.unlock(key)
        checking = false
        if ok { dismiss() } else { failed = true }
    }
}
