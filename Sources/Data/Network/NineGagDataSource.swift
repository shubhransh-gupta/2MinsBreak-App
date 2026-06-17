import Foundation

struct NineGagDataSource: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchTrendingMemes(pageToken: String?) async throws -> PagedResult<Meme> {
        let indianMemes = try await fetchIndianComedyMemes(pageToken: pageToken)
        if !indianMemes.values.isEmpty {
            return indianMemes
        }

        return try await fetchNineGagMemes(pageToken: pageToken)
    }

    private func fetchIndianComedyMemes(pageToken: String?) async throws -> PagedResult<Meme> {
        var allMemes: [Meme] = []

        for url in APIConfiguration.indianComedyMemeAPIURLs() {
            do {
                var request = URLRequest(url: url)
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                request.setValue("2MinsBreak/1.0", forHTTPHeaderField: "User-Agent")

                let (data, response) = try await session.data(for: request)
                guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
                    continue
                }

                let decoded = try JSONDecoder().decode(MemeAPIResponse.self, from: data)
                allMemes.append(contentsOf: decoded.memes.compactMap { $0.toMeme() })
            } catch {
                continue
            }
        }

        let uniqueMemes = Array(
            Dictionary(grouping: allMemes, by: \.id)
                .compactMap { $0.value.first }
                .shuffled()
                .prefix(40)
        )

        if uniqueMemes.isEmpty {
            return PagedResult(values: [], nextToken: pageToken)
        }

        let nextSeed = (pageToken.flatMap(Int.init) ?? 0) + 1
        return PagedResult(values: uniqueMemes, nextToken: String(nextSeed))
    }

    private func fetchNineGagMemes(pageToken: String?) async throws -> PagedResult<Meme> {
        var components = URLComponents(url: APIConfiguration.nineGagHotPostsURL, resolvingAgainstBaseURL: false)!
        var queryItems = components.queryItems ?? []
        if let pageToken {
            queryItems.append(URLQueryItem(name: "after", value: pageToken))
        }
        components.queryItems = queryItems

        guard let url = components.url else {
            throw NineGagError.requestFailed
        }

        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
            forHTTPHeaderField: "User-Agent"
        )

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
            throw NineGagError.requestFailed
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let decoded = try decoder.decode(NineGagResponse.self, from: data)
        let memes = decoded.data.posts.compactMap { $0.toMeme() }

        if memes.isEmpty {
            throw NineGagError.noMemesFound
        }

        return PagedResult(values: memes, nextToken: decoded.data.nextCursor)
    }
}

enum NineGagError: LocalizedError {
    case requestFailed
    case noMemesFound

    var errorDescription: String? {
        switch self {
        case .requestFailed:
            return "Failed to load memes from 9GAG."
        case .noMemesFound:
            return "No memes were found in the response."
        }
    }
}

// MARK: - Response Models

private struct NineGagResponse: Decodable {
    let data: NineGagData
}

private struct NineGagData: Decodable {
    let posts: [NineGagPost]
    let nextCursor: String?
}

private struct NineGagPost: Decodable {
    let id: String
    let title: String
    let type: String
    let upVoteCount: Int
    let hasAudio: Bool?
    let images: NineGagImages?
    let postUrl: String?

    func toMeme() -> Meme? {
        guard let media = images?.bestMedia else { return nil }

        let urlString = postUrl ?? "https://9gag.com/gag/\(id)"
        guard let postURL = URL(string: urlString) else { return nil }

        return Meme(
            id: id,
            title: title,
            mediaURL: media.url,
            previewImageURL: images?.bestImageURL,
            mediaKind: media.kind,
            hasAudio: hasAudio ?? false,
            upvoteCount: upVoteCount,
            postURL: postURL
        )
    }
}

private struct NineGagImages: Decodable {
    let image700: NineGagImageURL?
    let image460: NineGagImageURL?
    let image300: NineGagImageURL?
    let image460sv: NineGagImageURL?
    let image460svwm: NineGagImageURL?
    let image460svac: NineGagImageURL?
    let image460svwmac: NineGagImageURL?

    var bestImageURL: URL? {
        if let url = image700?.url { return url }
        if let url = image460?.url { return url }
        return image300?.url
    }

    var bestMedia: NineGagMedia? {
        if let url = image460svac?.url {
            return NineGagMedia(url: url, kind: .video)
        }
        if let url = image460svwmac?.url {
            return NineGagMedia(url: url, kind: .video)
        }
        if let url = image460sv?.url {
            return NineGagMedia(url: url, kind: .video)
        }
        if let url = image460svwm?.url {
            return NineGagMedia(url: url, kind: .video)
        }
        if let url = bestImageURL {
            return NineGagMedia(url: url, kind: .image)
        }
        return nil
    }
}

private struct NineGagImageURL: Decodable {
    let url: URL
}

private struct NineGagMedia {
    let url: URL
    let kind: Meme.MediaKind
}

// MARK: - Meme API Response Models

private struct MemeAPIResponse: Decodable {
    let memes: [MemeAPIPost]
}

private struct MemeAPIPost: Decodable {
    let postLink: URL?
    let subreddit: String
    let title: String
    let url: URL
    let nsfw: Bool
    let spoiler: Bool
    let ups: Int
    let preview: [URL]?

    func toMeme() -> Meme? {
        guard !nsfw, !spoiler else { return nil }

        let lowercasedPath = url.pathExtension.lowercased()
        let mediaKind: Meme.MediaKind = ["mp4", "mov", "webm"].contains(lowercasedPath) ? .video : .image
        let id = [subreddit, postLink?.absoluteString ?? url.absoluteString].joined(separator: "::")

        return Meme(
            id: id,
            title: title,
            mediaURL: url,
            previewImageURL: preview?.last ?? preview?.first,
            mediaKind: mediaKind,
            hasAudio: mediaKind == .video,
            upvoteCount: ups,
            postURL: postLink ?? url
        )
    }
}
