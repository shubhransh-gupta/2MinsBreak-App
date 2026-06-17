import Foundation

struct MemesRepository: MemesRepositoryProtocol {
    private let dataSource: NineGagDataSource

    init(dataSource: NineGagDataSource = NineGagDataSource()) {
        self.dataSource = dataSource
    }

    func fetchMemes(pageToken: String?) async throws -> PagedResult<Meme> {
        try await dataSource.fetchTrendingMemes(pageToken: pageToken)
    }
}
