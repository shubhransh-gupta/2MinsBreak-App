import Foundation

protocol MarketBriefRepositoryProtocol: Sendable {
    func fetchBriefs(preference: NewsPreference, pageToken: String?) async throws -> PagedResult<NewsBrief>
}
