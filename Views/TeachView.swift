import SwiftUI

struct TeachView: View {
    @EnvironmentObject private var memory: MemoryViewModel
    @EnvironmentObject private var auth: AuthStore
    @FocusState private var focused: Field?

    private enum Field {
        case title
        case detail
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Lo que van a escribir. Ej. hola como estas", text: $memory.title)
                        .focused($focused, equals: .title)
                    TextField("Lo que NANI debe contestar",
                              text: $memory.detail, axis: .vertical)
                        .lineLimit(3...7)
                        .focused($focused, equals: .detail)
                } header: {
                    Text("Nueva enseñanza")
                } footer: {
                    if auth.isAdmin {
                        Text("Se guarda en tu servidor. NANI busca por el primer campo y contesta con el segundo.")
                    } else {
                        Text("Entra como administrador en Ajustes para guardar en tu servidor.")
                            .foregroundStyle(.orange)
                    }
                }
                .listRowBackground(Color.naniPanel)

                Section {
                    Button {
                        memory.addMemory()
                        focused = nil
                    } label: {
                        Label("Guardar en la memoria", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(!auth.isAdmin ||
                              memory.title.trimmingCharacters(in: .whitespaces).isEmpty ||
                              memory.detail.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .listRowBackground(Color.naniPanel)
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color.naniBackground)
            .navigationTitle("Enseñar a NANI")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Listo") { focused = nil }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
