import Foundation

struct MarketNewsDataSource: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchArticles(preference: NewsPreference, page: Int) async throws -> PagedResult<RSSFeedItem> {
        var allItems: [RSSFeedItem] = []

        for feedURL in APIConfiguration.marketNewsFeedURLs(for: preference, page: page) {
            do {
                let (data, response) = try await session.data(from: feedURL)
                guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
                    continue
                }

                let sourceName = sourceName(for: feedURL)
                let items = try RSSFeedParser.parse(data: data, sourceName: sourceName)
                allItems.append(contentsOf: items)
            } catch {
                continue
            }
        }

        if allItems.isEmpty {
            throw MarketNewsError.noArticlesFound
        }

        let sorted = allItems.sorted { ($0.publishedAt ?? .distantPast) > ($1.publishedAt ?? .distantPast) }
        return PagedResult(values: sorted, nextToken: String(page + 1))
    }

    private func sourceName(for url: URL) -> String {
        guard let host = url.host() else { return "News" }

        if host.contains("thehindu.com") {
            return "The Hindu"
        }

        if host.contains("timesofindia.indiatimes.com") {
            return "Times of India"
        }

        if host.contains("news.google.com") {
            return "Google News"
        }

        return host
            .replacingOccurrences(of: "www.", with: "")
            .replacingOccurrences(of: "feeds.", with: "")
    }
}

enum MarketNewsError: LocalizedError {
    case noArticlesFound

    var errorDescription: String? {
        switch self {
        case .noArticlesFound:
            return "No market news articles could be loaded."
        }
    }
}
