import SwiftUI

struct MemoryView: View {
    @EnvironmentObject private var memory: MemoryViewModel

    var body: some View {
        NavigationStack {
            Group {
                if memory.items.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "brain")
                            .font(.system(size: 42))
                            .foregroundStyle(Color.naniAccent)
                        Text("Tu memoria está vacía")
                            .font(.title3.weight(.semibold))
                        Text("Lo que guardes en la sección Enseñar aparecerá aquí.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(memory.items) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(item.title).font(.headline)
                                Text(item.detail)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, 5)
                            .listRowBackground(Color.naniPanel)
                        }
                        .onDelete(perform: memory.delete)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.naniBackground)
            .navigationTitle("Memoria")
            .task { await memory.refresh() }
        }
    }
}
