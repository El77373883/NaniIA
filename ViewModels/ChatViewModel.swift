import Foundation
import Combine

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var draft = ""
    @Published var isSending = false

    private let store = LocalStore.shared

    init() {
        messages = store.load([ChatMessage].self, from: "conversation.json") ?? [
            ChatMessage(role: .assistant,
                        text: "Hola. Soy NANI. Estoy lista para aprender contigo. ¿Qué hacemos hoy?")
        ]
    }

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }
        draft = ""

        let userMessage = ChatMessage(role: .user, text: text)
        let reply = ChatMessage(
            role: .assistant,
            text: "Mensaje guardado en tu servidor. Mi cerebro todavía no está conectado."
        )
        messages.append(userMessage)
        messages.append(reply)
        persist()

        Task {
            try? await NANIAPI.shared.saveMessage(userMessage)
            try? await NANIAPI.shared.saveMessage(reply)
        }
    }

    func clearConversation() {
        messages = [
            ChatMessage(role: .assistant,
                        text: "Conversación nueva. ¿Qué quieres enseñarme?")
        ]
        persist()
    }

    private func persist() {
        store.save(messages, as: "conversation.json")
    }
}
