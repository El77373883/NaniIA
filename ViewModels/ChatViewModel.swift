import Foundation
import Combine

struct PendingFile: Equatable {
    let name: String
    let data: Data
}

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var draft = ""
    @Published var isSending = false
    @Published var pending: PendingFile?
    @Published var attachError: String?

    private let store = LocalStore.shared
    private let maxBytes = 15_000_000

    init() {
        messages = store.load([ChatMessage].self, from: "conversation.json") ?? [
            ChatMessage(role: .assistant,
                        text: "Hola. Soy NANI. Estoy lista para aprender contigo. ¿Qué hacemos hoy?")
        ]
    }

    func attach(url: URL) {
        let ok = url.startAccessingSecurityScopedResource()
        defer { if ok { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            attachError = "No pude leer el archivo."
            return
        }
        attach(data: data, name: url.lastPathComponent)
    }

    func attach(data: Data, name: String) {
        guard data.count <= maxBytes else {
            attachError = "El archivo pesa más de 15 MB."
            return
        }
        pending = PendingFile(name: name, data: data)
    }

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        let file = pending
        guard !text.isEmpty || file != nil, !isSending else { return }
        draft = ""
        pending = nil

        let userMessage = ChatMessage(role: .user, text: text, attachmentName: file?.name)
        messages.append(userMessage)
        persist()
        isSending = true

        Task {
            var uploadFailed = false
            if let file = file {
                do {
                    try await NANIAPI.shared.upload(data: file.data, filename: file.name)
                } catch {
                    uploadFailed = true
                }
            }
            try? await NANIAPI.shared.saveMessage(userMessage)

            let replyText: String
            if uploadFailed {
                replyText = "No pude subir el archivo. Revisa tu conexión."
            } else if text.isEmpty {
                replyText = "Archivo guardado en tu servidor."
            } else {
                do {
                    let name = UserDefaults.standard.string(forKey: "userName") ?? ""
                    replyText = try await NANIAPI.shared.chat(text, name: name)
                } catch {
                    replyText = "No pude conectar con el servidor. Revisa tu conexión."
                }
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
        pending = nil
        persist()
    }

    private func persist() {
        store.save(messages, as: "conversation.json")
    }
}
