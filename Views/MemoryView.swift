import SwiftUI

private struct EditorTarget: Identifiable {
    let id = UUID()
    let item: MemoryItem?
}

private func answerCount(_ detail: String) -> Int {
    detail.split(separator: "\n")
        .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        .count
}

struct MemoryView: View {
    @EnvironmentObject private var memory: MemoryViewModel
    @EnvironmentObject private var auth: AuthStore
    @State private var query = ""
    @State private var target: EditorTarget?

    private var filtered: [MemoryItem] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return memory.items }
        return memory.items.filter {
            $0.title.localizedCaseInsensitiveContains(q) ||
            $0.detail.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if !auth.isAdmin {
                    emptyState(icon: "lock",
                               title: "Solo para el administrador",
                               text: "Entra como administrador en Ajustes para ver y editar lo que NANI aprendió.")
                } else if memory.items.isEmpty {
                    emptyState(icon: "brain",
                               title: "Tu memoria está vacía",
                               text: "Toca + para agregar tu primera enseñanza.")
                } else {
                    list
                }
            }
            .background(Color.naniBackground)
            .navigationTitle("Memoria")
            .toolbar {
                if auth.isAdmin {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            target = EditorTarget(item: nil)
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("Nueva enseñanza")
                    }
                }
            }
            .task { await memory.refresh() }
            .sheet(item: $target) { t in
                MemoryEditor(item: t.item)
            }
        }
    }

    private var list: some View {
        List {
            ForEach(filtered) { item in
                Button {
                    target = EditorTarget(item: item)
                } label: {
                    row(item)
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.naniPanel)
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        withAnimation { memory.delete(item) }
                    } label: {
                        Label("Borrar", systemImage: "trash")
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .refreshable { await memory.refresh() }
        .searchable(text: $query, prompt: "Buscar enseñanzas")
    }

    private func row(_ item: MemoryItem) -> some View {
        let n = answerCount(item.detail)
        return HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(item.detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                HStack(spacing: 8) {
                    Text(n == 1 ? "1 respuesta" : "\(n) respuestas")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.naniAccent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.naniAccent.opacity(0.12), in: Capsule())
                    Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
    }

    private func emptyState(icon: String, title: String, text: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 42))
                .foregroundStyle(Color.naniAccent)
            Text(title)
                .font(.title3.weight(.semibold))
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MemoryEditor: View {
    @EnvironmentObject private var memory: MemoryViewModel
    @Environment(\.dismiss) private var dismiss

    let item: MemoryItem?
    @State private var title: String
    @State private var detail: String
    @State private var saving = false
    @State private var failed = false
    @FocusState private var focused: Bool

    init(item: MemoryItem?) {
        self.item = item
        _title = State(initialValue: item?.title ?? "")
        _detail = State(initialValue: item?.detail ?? "")
    }

    private var canSave: Bool {
        !saving &&
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Ej. hola bro", text: $title)
                        .focused($focused)
                } header: {
                    Text("Si escriben")
                } footer: {
                    Text("Escríbelo como lo diría la gente, sin signos.")
                }
                .listRowBackground(Color.naniPanel)

                Section {
                    TextEditor(text: $detail)
                        .frame(minHeight: 170)
                        .scrollContentBackground(.hidden)
                        .focused($focused)
                } header: {
                    let n = answerCount(detail)
                    Text(n == 1 ? "NANI responde (1 respuesta)" : "NANI responde (\(n) respuestas)")
                } footer: {
                    Text("Una respuesta por línea. Si hay varias, NANI elige una al azar. Usa {nombre} para poner el nombre de la persona.")
                }
                .listRowBackground(Color.naniPanel)

                if let item = item {
                    Section {
                        Button("Eliminar enseñanza", role: .destructive) {
                            memory.delete(item)
                            dismiss()
                        }
                    }
                    .listRowBackground(Color.naniPanel)
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color.naniBackground)
            .navigationTitle(item == nil ? "Nueva enseñanza" : "Editar enseñanza")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if saving {
                        ProgressView()
                    } else {
                        Button("Guardar") { Task { await save() } }
                            .fontWeight(.semibold)
                            .disabled(!canSave)
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Listo") { focused = false }
                        .fontWeight(.semibold)
                }
            }
            .alert("No se pudo guardar", isPresented: $failed) {
                Button("Entendido", role: .cancel) {}
            } message: {
                Text("Revisa tu conexión y que hayas entrado como administrador.")
            }
        }
    }

    private func save() async {
        saving = true
        let ok = await memory.save(existing: item, title: title, detail: detail)
        saving = false
        if ok { dismiss() } else { failed = true }
    }
}
