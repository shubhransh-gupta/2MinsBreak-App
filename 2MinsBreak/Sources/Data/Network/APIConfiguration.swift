import Foundation

enum APIConfiguration: Sendable {
    static var youtubeAPIKey: String? {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "YOUTUBE_API_KEY") as? String,
              !key.isEmpty else { return nil }
        return key
    }

    static let youtubeRSSChannelIDs = [
        "UCX6OQ3DkcsbYNE6H8uQQuVA", // MrBeast — high-volume short-form
        "UC-lHJZR3Gqxm24_Vd_AJ5Yw", // PewDiePie
        "UCBJycsmduvYEL83R_U4JriQ", // MKBHD
    ]

    static let marketNewsFeedURLs: [URL] = [
        URL(string: "https://feeds.bbci.co.uk/news/business/rss.xml")!,
        URL(string: "https://www.cnbc.com/id/100003114/device/rss/rss.html")!,
    ]

    static func marketNewsFeedURLs(for preference: NewsPreference, page: Int) -> [URL] {
        var components = URLComponents(string: "https://news.google.com/rss/search")!
        let locale = preference.location.googleNewsLocale
        let query = [preference.searchQuery, marketNewsQueryVariant(for: page)]
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "hl", value: locale.hl),
            URLQueryItem(name: "gl", value: locale.gl),
            URLQueryItem(name: "ceid", value: locale.ceid),
        ]

        let googleNewsFeed = [components.url].compactMap { $0 }

        if preference.location == .india {
            return indiaNewsFeedURLs(for: preference.genre, page: page) + googleNewsFeed
        }

        return googleNewsFeed + (page == 0 ? marketNewsFeedURLs : [])
    }

    private static func indiaNewsFeedURLs(for genre: NewsPreference.Genre, page: Int) -> [URL] {
        guard page == 0 else { return [] }

        let hinduBusiness = URL(string: "https://www.thehindu.com/business/feeder/default.rss")!
        let hinduMarkets = URL(string: "https://www.thehindu.com/business/markets/feeder/default.rss")!
        let hinduTech = URL(string: "https://www.thehindu.com/sci-tech/technology/feeder/default.rss")!
        let hinduNational = URL(string: "https://www.thehindu.com/news/national/feeder/default.rss")!

        let toiBusiness = URL(string: "https://timesofindia.indiatimes.com/rssfeeds/1898055.cms")!
        let toiIndia = URL(string: "https://timesofindia.indiatimes.com/rssfeeds/296589292.cms")!
        let toiTechnology = URL(string: "https://timesofindia.indiatimes.com/rssfeeds/66949542.cms")!

        switch genre {
        case .markets, .finance, .crypto:
            return [hinduMarkets, hinduBusiness, toiBusiness, hinduNational, toiIndia]
        case .technology, .startups:
            return [hinduTech, toiTechnology, hinduBusiness, toiBusiness]
        case .globalBusiness:
            return [hinduBusiness, toiBusiness, hinduNational, toiIndia]
        }
    }

    private static func marketNewsQueryVariant(for page: Int) -> String {
        let variants = [
            "",
            "latest",
            "analysis",
            "today",
            "breaking",
            "earnings",
            "policy",
            "investors",
            "companies",
            "economy",
        ]
        return variants[page % variants.count]
    }

    static let nineGagHotPostsURL = URL(string: "https://9gag.com/v1/group-posts/group/default/type/hot?count=30")!
    static let pinterestMemesURL = URL(string: "https://in.pinterest.com/sharmageetika276/memes/")!

    static let indianComedyMemeSubreddits = [
        "IndianDankMemes",
        "dankinindia",
        "memesindia",
        "IndianMemeTemplates",
        "desimemes",
        "india",
        "memes",
        "dankmemes",
        "wholesomememes",
        "me_irl",
        "funny",
    ]

    static func indianComedyMemeAPIURLs(count: Int = 50) -> [URL] {
        indianComedyMemeSubreddits
            .shuffled()
            .compactMap { subreddit in
                URL(string: "https://meme-api.com/gimme/\(subreddit)/\(count)")
            }
    }
}
