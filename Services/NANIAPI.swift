import Foundation

/// Conexión preparada para el backend propio de NANI.
/// Cambia baseURL cuando el servidor y HTTPS estén configurados.
struct NANIAPI {
    static let shared = NANIAPI()
    private let baseURL = URL(string: "https://api.example.com")!

    func send(message: String, conversation: [ChatMessage]) async throws -> String {
        var request = URLRequest(url: baseURL.appendingPathComponent("v1/chat"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload = ChatRequest(
            message: message,
            history: conversation.map {
                ChatRequest.Line(role: $0.role.rawValue, content: $0.text)
            }
        )
        request.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(ChatResponse.self, from: data).reply
    }
}

private struct ChatRequest: Encodable {
    struct Line: Encodable {
        let role: String
        let content: String
    }
    let message: String
    let history: [Line]
}

private struct ChatResponse: Decodable {
    let reply: String
}
