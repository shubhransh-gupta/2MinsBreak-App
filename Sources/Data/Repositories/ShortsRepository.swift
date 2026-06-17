import Foundation

struct ShortsRepository: ShortsRepositoryProtocol {
    private let dataSource: YouTubeDataSource

    init(dataSource: YouTubeDataSource = YouTubeDataSource()) {
        self.dataSource = dataSource
    }

    func fetchShorts(preference: ShortsPreference, pageToken: String?) async throws -> PagedResult<ShortVideo> {
        try await dataSource.fetchShorts(preference: preference, pageToken: pageToken)
    }
}
