import Foundation

protocol MemesRepositoryProtocol: Sendable {
    func fetchMemes(pageToken: String?) async throws -> PagedResult<Meme>
}
