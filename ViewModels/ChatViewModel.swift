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
        messages.append(userMessage)
        persist()
        isSending = true

        Task {
            try? await NANIAPI.shared.saveMessage(userMessage)
            let replyText: String
            do {
                replyText = try await NANIAPI.shared.chat(text)
            } catch {
                replyText = "No pude conectar con el servidor. Revisa tu conexión."
            }
            let reply = ChatMessage(role: .assistant, text: replyText)
            messages.append(reply)
            persist()
            isSending = false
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
