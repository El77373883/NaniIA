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
        messages.append(ChatMessage(role: .user, text: text))
        persist()

        // Mientras conectamos el backend propio, la app no inventa respuestas.
        messages.append(ChatMessage(
            role: .assistant,
            text: "He recibido tu mensaje. Mi conexión con el cerebro de NANI todavía no está configurada. Cuando conectemos tu servidor, podré procesarlo."
        ))
        persist()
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
