import Foundation
import Observation

@MainActor
@Observable
final class DeveloperDetailViewModel {
    private(set) var developerDetail: DeveloperDetail?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    let username: String
    private let service = DeveloperDetailService()

    init(username: String) {
        self.username = username
    }

    func load() async {
        guard !isLoading, developerDetail == nil else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let detail = try await service.fetchDeveloperDetail(for: username)
            try Task.checkCancellation()
            developerDetail = detail
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
