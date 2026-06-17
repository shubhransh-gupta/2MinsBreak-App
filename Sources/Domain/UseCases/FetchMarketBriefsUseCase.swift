import Foundation

struct FetchMarketBriefsUseCase: Sendable {
    private let repository: any MarketBriefRepositoryProtocol

    init(repository: any MarketBriefRepositoryProtocol) {
        self.repository = repository
    }

    func execute(
        preference: NewsPreference,
        pageToken: String? = nil
    ) async throws -> PagedResult<NewsBrief> {
        try await repository.fetchBriefs(preference: preference, pageToken: pageToken)
    }
}
