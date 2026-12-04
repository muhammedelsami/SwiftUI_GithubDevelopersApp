import Foundation

struct DeveloperSearchService {
    func fetchDevelopers(in city: String, page: Int, perPage: Int = 20) async throws -> GitHubResponse {
        var components = URLComponents(string: "https://api.github.com/search/users")
        components?.queryItems = [
            URLQueryItem(name: "q", value: "location:\(city)"),
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "per_page", value: String(perPage))
        ]
        guard let url = components?.url else {
            throw GitHubServiceError.invalidResponse
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        try validate(response)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(GitHubResponse.self, from: data)
    }
}
