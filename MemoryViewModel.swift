import Foundation
import Combine

@MainActor
final class MemoryViewModel: ObservableObject {
    @Published var items: [MemoryItem] = []
    @Published var title = ""
    @Published var detail = ""

    init() {
        items = LocalStore.shared.load([MemoryItem].self, from: "memories.json") ?? []
    }

    func addMemory() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanDetail = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty, !cleanDetail.isEmpty else { return }
        items.insert(MemoryItem(title: cleanTitle, detail: cleanDetail), at: 0)
        title = ""
        detail = ""
        LocalStore.shared.save(items, as: "memories.json")
    }

    func delete(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            items.remove(at: index)
        }
        LocalStore.shared.save(items, as: "memories.json")
    }
}
