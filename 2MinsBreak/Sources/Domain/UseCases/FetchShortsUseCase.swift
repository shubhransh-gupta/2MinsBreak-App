import Foundation

struct FetchShortsUseCase: Sendable {
    private let repository: any ShortsRepositoryProtocol

    init(repository: any ShortsRepositoryProtocol) {
        self.repository = repository
    }

    func execute(
        preference: ShortsPreference,
        pageToken: String? = nil
    ) async throws -> PagedResult<ShortVideo> {
        try await repository.fetchShorts(preference: preference, pageToken: pageToken)
    }
}
