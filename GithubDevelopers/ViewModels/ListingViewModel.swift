import Foundation
import Observation

@MainActor
@Observable
final class ListingViewModel {
    private(set) var developers: [Developer] = []
    private(set) var totalDevelopers = 0
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var isGridView = false

    let city: String
    private let service = DeveloperSearchService()
    private var currentPage = 0
    private let pageSize = 20

    init(city: String) {
        self.city = city
    }

    var canLoadMore: Bool {
        !isLoading && (currentPage == 0 || developers.count < min(totalDevelopers, 1_000))
    }

    func loadInitial() async {
        guard currentPage == 0 else { return }
        await loadMore()
    }

    func loadMore() async {
        guard canLoadMore else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let nextPage = currentPage + 1
            let response = try await service.fetchDevelopers(in: city, page: nextPage, perPage: pageSize)
            try Task.checkCancellation()
            developers.append(contentsOf: response.items)
            totalDevelopers = response.totalCount
            currentPage = nextPage
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refresh() async {
        guard !isLoading else { return }
        developers = []
        totalDevelopers = 0
        currentPage = 0
        await loadMore()
    }
}
