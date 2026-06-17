import Foundation

struct NewsBrief: Identifiable, Equatable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let articleURL: URL
    let imageURL: URL?
    let sourceName: String
    let publishedAt: Date?
}
