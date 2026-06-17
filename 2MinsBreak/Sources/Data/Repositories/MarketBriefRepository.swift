import Foundation

struct MarketBriefRepository: MarketBriefRepositoryProtocol {
    private let dataSource: MarketNewsDataSource
    private let summarizer: SummarizeToSixtyWordsUseCase

    init(
        dataSource: MarketNewsDataSource = MarketNewsDataSource(),
        summarizer: SummarizeToSixtyWordsUseCase = SummarizeToSixtyWordsUseCase()
    ) {
        self.dataSource = dataSource
        self.summarizer = summarizer
    }

    func fetchBriefs(preference: NewsPreference, pageToken: String?) async throws -> PagedResult<NewsBrief> {
        let page = pageToken.flatMap(Int.init) ?? 0
        let articlesPage = try await dataSource.fetchArticles(preference: preference, page: page)

        let briefs = articlesPage.values.map { article in
            let body = article.description.isEmpty ? article.title : article.description
            let summary = summarizer.execute(text: body)

            return NewsBrief(
                id: article.id,
                title: article.title,
                summary: summary,
                articleURL: article.link,
                imageURL: article.imageURL,
                sourceName: article.sourceName,
                publishedAt: article.publishedAt
            )
        }

        return PagedResult(values: briefs, nextToken: articlesPage.nextToken)
    }
}
