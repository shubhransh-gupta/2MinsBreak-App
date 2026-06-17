import Foundation

struct FetchMemesUseCase: Sendable {
    private let repository: any MemesRepositoryProtocol

    init(repository: any MemesRepositoryProtocol) {
        self.repository = repository
    }

    func execute(pageToken: String? = nil) async throws -> PagedResult<Meme> {
        try await repository.fetchMemes(pageToken: pageToken)
    }
}
