import Foundation

protocol ShortsRepositoryProtocol: Sendable {
    func fetchShorts(preference: ShortsPreference, pageToken: String?) async throws -> PagedResult<ShortVideo>
}
