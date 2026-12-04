import Foundation

enum GitHubServiceError: LocalizedError {
    case invalidResponse
    case rateLimited
    case serverError

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "GitHub returned an unexpected response. Please try again."
        case .rateLimited:
            return "GitHub's request limit has been reached. Please try again later."
        case .serverError:
            return "GitHub is unavailable right now. Please try again."
        }
    }
}

struct DeveloperDetailService {
    func fetchDeveloperDetail(for username: String) async throws -> DeveloperDetail {
        guard let baseURL = URL(string: "https://api.github.com/users/") else {
            throw GitHubServiceError.invalidResponse
        }
        let url = baseURL.appendingPathComponent(username)
        let (data, response) = try await URLSession.shared.data(from: url)
        try validate(response)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(DeveloperDetail.self, from: data)
    }
}

func validate(_ response: URLResponse) throws {
    guard let response = response as? HTTPURLResponse else {
        throw GitHubServiceError.invalidResponse
    }
    switch response.statusCode {
    case 200..<300:
        return
    case 403, 429:
        throw GitHubServiceError.rateLimited
    default:
        throw GitHubServiceError.serverError
    }
}
