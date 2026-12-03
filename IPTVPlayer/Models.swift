import Foundation

struct Channel: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var group: String
    var url: String

    init(id: UUID = UUID(), name: String, group: String = "未分组", url: String) {
        self.id = id
        self.name = name
        self.group = group
        self.url = url
    }
}
