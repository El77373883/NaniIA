import Foundation

enum NANIConfig {
    static let baseURL = URL(string: "https://naniia.duckdns.org")!
    static let userToken = "727ywuwu726uX727ywuwu61"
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

    private func run(_ path: String, method: String, body: Data? = nil, token: String? = nil) async throws -> Data {
        let bearer = token ?? Keychain.load() ?? NANIConfig.userToken
        var request = URLRequest(url: NANIConfig.baseURL.appendingPathComponent(path))
        request.httpMethod = method
        request.timeoutInterval = 20
        request.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")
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

    func verifyAdmin(token: String) async -> Bool {
        do {
            _ = try await run("v1/memories", method: "GET", token: token)
            return true
        } catch {
            return false
        }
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
