import Foundation

struct YouTubeDataSource: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchShorts(preference: ShortsPreference, pageToken: String?) async throws -> PagedResult<ShortVideo> {
        if let apiKey = APIConfiguration.youtubeAPIKey {
            do {
                let apiResults = try await fetchFromYouTubeAPI(
                    apiKey: apiKey,
                    preference: preference,
                    pageToken: pageToken
                )
                if !apiResults.values.isEmpty {
                    return apiResults
                }
            } catch {
                // Fall through to RSS if API fails (quota, key restrictions, etc.)
            }
        }

        guard pageToken == nil else {
            return PagedResult(values: [], nextToken: nil)
        }

        let rssResults = try await fetchFromRSSFeeds()
        if !rssResults.values.isEmpty {
            return rssResults
        }

        return PagedResult(values: fallbackVideos, nextToken: nil)
    }

    private func fetchFromYouTubeAPI(
        apiKey: String,
        preference: ShortsPreference,
        pageToken: String?
    ) async throws -> PagedResult<ShortVideo> {
        var components = URLComponents(string: "https://www.googleapis.com/youtube/v3/search")!
        var queryItems = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "type", value: "video"),
            URLQueryItem(name: "videoDuration", value: "short"),
            URLQueryItem(name: "videoEmbeddable", value: "true"),
            URLQueryItem(name: "maxResults", value: "25"),
            URLQueryItem(name: "order", value: "date"),
            URLQueryItem(name: "relevanceLanguage", value: "en"),
            URLQueryItem(name: "q", value: preference.genre.searchQuery),
            URLQueryItem(name: "key", value: apiKey),
        ]
        if let pageToken {
            queryItems.append(URLQueryItem(name: "pageToken", value: pageToken))
        }
        components.queryItems = queryItems

        guard let url = components.url else { return PagedResult(values: [], nextToken: nil) }

        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else { return PagedResult(values: [], nextToken: nil) }

        if !(200 ... 299).contains(http.statusCode) {
            if let apiError = try? JSONDecoder().decode(YouTubeAPIErrorResponse.self, from: data) {
                throw YouTubeDataSourceError.apiError(apiError.error.message)
            }
            throw YouTubeDataSourceError.httpError(http.statusCode)
        }

        let decoded = try JSONDecoder().decode(YouTubeSearchResponse.self, from: data)
        let videos = decoded.items.compactMap { item -> ShortVideo? in
            guard let videoID = item.id.videoId else { return nil }
            let snippet = item.snippet
            return ShortVideo(
                id: videoID,
                title: snippet.title,
                channelName: snippet.channelTitle,
                thumbnailURL: snippet.thumbnails.bestURL
            )
        }

        return PagedResult(values: videos, nextToken: decoded.nextPageToken)
    }

    private func fetchFromRSSFeeds() async throws -> PagedResult<ShortVideo> {
        var allVideos: [ShortVideo] = []

        for channelID in APIConfiguration.youtubeRSSChannelIDs {
            let feedURL = URL(string: "https://www.youtube.com/feeds/videos.xml?channel_id=\(channelID)")!
            do {
                let (data, response) = try await session.data(from: feedURL)
                guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
                    continue
                }
                let videos = try parseYouTubeAtomFeed(data: data)
                allVideos.append(contentsOf: videos)
            } catch {
                continue
            }
        }

        return PagedResult(values: Array(allVideos.prefix(30)), nextToken: nil)
    }

    private func parseYouTubeAtomFeed(data: Data) throws -> [ShortVideo] {
        let delegate = YouTubeAtomParserDelegate()
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        guard parser.parse() else { return [] }
        return delegate.videos
    }

    private var fallbackVideos: [ShortVideo] {
        [
            ShortVideo(id: "TelQ4qeNnfk", title: "YouTube Shorts", channelName: "YouTube", thumbnailURL: nil),
            ShortVideo(id: "dQw4w9WgXcQ", title: "Never Gonna Give You Up", channelName: "Rick Astley", thumbnailURL: nil),
            ShortVideo(id: "9bZkp7q19f0", title: "Gangnam Style", channelName: "PSY", thumbnailURL: nil),
        ]
    }
}

enum YouTubeDataSourceError: LocalizedError {
    case apiError(String)
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .apiError(let message):
            return "YouTube API: \(message)"
        case .httpError(let code):
            return "YouTube API returned HTTP \(code)."
        }
    }
}

// MARK: - YouTube Atom Feed Parser

private final class YouTubeAtomParserDelegate: NSObject, XMLParserDelegate {
    private(set) var videos: [ShortVideo] = []

    private var currentElement = ""
    private var currentVideoID = ""
    private var currentTitle = ""
    private var currentAuthor = ""
    private var isInsideEntry = false

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        currentElement = qName ?? elementName
        if currentElement == "entry" {
            isInsideEntry = true
            currentVideoID = ""
            currentTitle = ""
            currentAuthor = ""
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard isInsideEntry else { return }

        switch currentElement {
        case "title":
            currentTitle += string
        case "name":
            currentAuthor += string
        case "yt:videoId":
            currentVideoID += string
        default:
            break
        }
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        let element = qName ?? elementName
        guard element == "entry" else { return }

        isInsideEntry = false
        let videoID = currentVideoID.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = currentTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let author = currentAuthor.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !videoID.isEmpty, !title.isEmpty else { return }

        let thumbnail = URL(string: "https://i.ytimg.com/vi/\(videoID)/hqdefault.jpg")
        videos.append(
            ShortVideo(
                id: videoID,
                title: title,
                channelName: author.isEmpty ? "YouTube" : author,
                thumbnailURL: thumbnail
            )
        )
    }
}

// MARK: - API Response Models

private struct YouTubeSearchResponse: Decodable {
    let items: [YouTubeSearchItem]
    let nextPageToken: String?
}

private struct YouTubeSearchItem: Decodable {
    let id: YouTubeVideoID
    let snippet: YouTubeSnippet
}

private struct YouTubeVideoID: Decodable {
    let videoId: String?
}

private struct YouTubeSnippet: Decodable {
    let title: String
    let channelTitle: String
    let thumbnails: YouTubeThumbnails
}

private struct YouTubeThumbnails: Decodable {
    let medium: YouTubeThumbnail?
    let high: YouTubeThumbnail?
    let `default`: YouTubeThumbnail?

    var bestURL: URL? {
        if let url = high?.url { return url }
        if let url = medium?.url { return url }
        return `default`?.url
    }
}

private struct YouTubeThumbnail: Decodable {
    let url: URL
}

private struct YouTubeAPIErrorResponse: Decodable {
    let error: YouTubeAPIError
}

private struct YouTubeAPIError: Decodable {
    let message: String
}
