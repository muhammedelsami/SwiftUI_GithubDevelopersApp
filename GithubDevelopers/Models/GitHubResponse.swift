import Foundation

struct GitHubResponse: Decodable {
    let totalCount: Int
    let items: [Developer]
}
