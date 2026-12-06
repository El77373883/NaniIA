import Foundation

enum NANIConfig {
    static let baseURL = URL(string: "https://naniia.duckdns.org")!
    static let token = "6eue7282837wyywy728ywu2672"
}

struct NANIAPI {
    static let shared = NANIAPI()

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private func run(_ path: String, method: String, body: Data? = nil) async throws -> Data {
        var request = URLRequest(url: NANIConfig.baseURL.appendingPathComponent(path))
        request.httpMethod = method
        request.timeoutInterval = 20
        request.setValue("Bearer \(NANIConfig.token)", forHTTPHeaderField: "Authorization")
        if let body = body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return data
    }

    func fetchMemories() async throws -> [MemoryItem] {
        let data = try await run("v1/memories", method: "GET")
        return try decoder.decode([MemoryItem].self, from: data)
    }

    func addMemory(_ item: MemoryItem) async throws {
        _ = try await run("v1/memories", method: "POST", body: try encoder.encode(item))
    }

    func deleteMemory(id: UUID) async throws {
        _ = try await run("v1/memories/\(id.uuidString)", method: "DELETE")
    }

    func saveMessage(_ message: ChatMessage) async throws {
        _ = try await run("v1/messages", method: "POST", body: try encoder.encode(message))
    }
}
