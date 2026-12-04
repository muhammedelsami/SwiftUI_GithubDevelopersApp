import Foundation

struct DeveloperDetail: Identifiable, Decodable {
    let id: Int
    let login: String
    let avatarUrl: URL
    let name: String?
    let company: String?
    let location: String?
    let bio: String?
    let publicRepos: Int
    let publicGists: Int
    let followers: Int
    let htmlUrl: URL
    let blog: String?
    let createdAt: Date
    let updatedAt: Date
}
