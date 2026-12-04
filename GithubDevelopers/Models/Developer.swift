import Foundation

struct Developer: Identifiable, Decodable {
    let id: Int
    let login: String
    let avatarUrl: URL
}
