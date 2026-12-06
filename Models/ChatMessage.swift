import Foundation

struct ChatMessage: Identifiable, Codable, Equatable {
    enum Role: String, Codable {
        case user
        case assistant
    }

    let id: UUID
    let role: Role
    var text: String
    let createdAt: Date
    var attachmentName: String?

    init(role: Role, text: String, createdAt: Date = .now, attachmentName: String? = nil) {
        self.id = UUID()
        self.role = role
        self.text = text
        self.createdAt = createdAt
        self.attachmentName = attachmentName
    }
}

struct MemoryItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var detail: String
    let createdAt: Date

    init(title: String, detail: String, createdAt: Date = .now) {
        self.id = UUID()
        self.title = title
        self.detail = detail
        self.createdAt = createdAt
    }
}
