import SwiftUI

struct TeachView: View {
    @EnvironmentObject private var memory: MemoryViewModel
    @FocusState private var focused: Field?

    private enum Field {
        case title
        case detail
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Ej. Mi proyecto se llama Hypernode", text: $memory.title)
                        .focused($focused, equals: .title)
                    TextField("Explica el dato que quieres que NANI recuerde",
                              text: $memory.detail, axis: .vertical)
                        .lineLimit(3...7)
                        .focused($focused, equals: .detail)
                } header: {
                    Text("Nueva enseñanza")
                } footer: {
                    Text("Esta versión guarda tus enseñanzas localmente en el iPhone. Después sincronizaremos la memoria con tu servidor.")
                }

                Section {
                    Button {
                        memory.addMemory()
                        focused = nil
                    } label: {
                        Label("Guardar en la memoria", systemImage: "brain")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(memory.title.trimmingCharacters(in: .whitespaces).isEmpty ||
                              memory.detail.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.naniBackground)
            .navigationTitle("Enseñar a NANI")
        }
    }
}
