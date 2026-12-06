import Foundation
import Combine

@MainActor
final class MemoryViewModel: ObservableObject {
    @Published var items: [MemoryItem] = []
    @Published var title = ""
    @Published var detail = ""

    init() {
        items = LocalStore.shared.load([MemoryItem].self, from: "memories.json") ?? []
        Task { await refresh() }
    }

    /// Solo el administrador sincroniza: baja los recuerdos y sube los pendientes.
    func refresh() async {
        guard AuthStore.shared.isAdmin else { return }
        do {
            let remote = try await NANIAPI.shared.fetchMemories()
            let remoteIDs = Set(remote.map { $0.id })
            let pending = items.filter { !remoteIDs.contains($0.id) }
            for item in pending {
                try await NANIAPI.shared.addMemory(item)
            }
            items = (remote + pending).sorted { $0.createdAt > $1.createdAt }
            persist()
        } catch {
            // Sin conexión: queda en el iPhone y se sube la próxima vez.
        }
    }

    /// Al cerrar sesión de administrador, se limpia la copia local.
    func reset() {
        items = []
        persist()
    }

    func addMemory() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanDetail = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, !cleanDetail.isEmpty else { return }
        items.insert(MemoryItem(title: cleanTitle, detail: cleanDetail), at: 0)
        title = ""
        detail = ""
        persist()
        Task { await refresh() }
    }

    func delete(at offsets: IndexSet) {
        var removed: [MemoryItem] = []
        for index in offsets.sorted(by: >) {
            removed.append(items.remove(at: index))
        }
        persist()
        Task {
            for item in removed {
                try? await NANIAPI.shared.deleteMemory(id: item.id)
            }
        }
    }

    private func persist() {
        LocalStore.shared.save(items, as: "memories.json")
    }
}
