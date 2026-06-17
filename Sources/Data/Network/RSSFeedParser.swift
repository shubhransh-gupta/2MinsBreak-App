import Foundation

struct RSSFeedItem: Sendable {
    let id: String
    let title: String
    let description: String
    let link: URL
    let imageURL: URL?
    let sourceName: String
    let publishedAt: Date?
}

enum RSSFeedParser {
    static func parse(data: Data, sourceName: String) throws -> [RSSFeedItem] {
        let delegate = RSSParserDelegate(sourceName: sourceName)
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        guard parser.parse() else {
            throw RSSParserError.parseFailed
        }
        return delegate.items
    }
}

enum RSSParserError: LocalizedError {
    case parseFailed
    case invalidURL

    var errorDescription: String? {
        switch self {
        case .parseFailed:
            return "Failed to parse RSS feed."
        case .invalidURL:
            return "Invalid article URL in feed."
        }
    }
}

private final class RSSParserDelegate: NSObject, XMLParserDelegate {
    private(set) var items: [RSSFeedItem] = []

    private let sourceName: String
    private var currentElement = ""
    private var currentTitle = ""
    private var currentDescription = ""
    private var currentLink = ""
    private var currentGUID = ""
    private var currentPubDate = ""
    private var currentImageURL: URL?
    private var isInsideItem = false

    init(sourceName: String) {
        self.sourceName = sourceName
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        currentElement = elementName
        if elementName == "item" || elementName == "entry" {
            isInsideItem = true
            currentTitle = ""
            currentDescription = ""
            currentLink = ""
            currentGUID = ""
            currentPubDate = ""
            currentImageURL = nil
        }

        if isInsideItem, elementName == "link", let href = attributeDict["href"], currentLink.isEmpty {
            currentLink = href
        }

        if isInsideItem, currentImageURL == nil {
            currentImageURL = imageURL(from: elementName, qualifiedName: qName, attributes: attributeDict)
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard isInsideItem else { return }

        switch currentElement {
        case "title":
            currentTitle += string
        case "description", "summary", "content":
            currentDescription += string
        case "link" where currentLink.isEmpty:
            currentLink += string
        case "guid", "id":
            currentGUID += string
        case "pubDate", "published", "updated":
            currentPubDate += string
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
        guard elementName == "item" || elementName == "entry" else { return }

        isInsideItem = false
        let trimmedLink = currentLink.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmedLink), !trimmedLink.isEmpty else { return }

        let title = currentTitle.strippingHTML().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        let imageURL = currentImageURL ?? currentDescription.firstHTMLImageURL()
        let description = currentDescription.strippingHTML().trimmingCharacters(in: .whitespacesAndNewlines)
        let guid = currentGUID.trimmingCharacters(in: .whitespacesAndNewlines)
        let id = guid.isEmpty ? url.absoluteString : guid

        items.append(
            RSSFeedItem(
                id: id,
                title: title,
                description: description,
                link: url,
                imageURL: imageURL,
                sourceName: sourceName,
                publishedAt: parseDate(currentPubDate)
            )
        )
    }

    private func imageURL(
        from elementName: String,
        qualifiedName: String?,
        attributes: [String: String]
    ) -> URL? {
        let element = qualifiedName ?? elementName
        let imageElementNames = ["media:thumbnail", "media:content", "enclosure", "thumbnail", "content"]
        guard imageElementNames.contains(element) else { return nil }

        if element == "enclosure",
           let type = attributes["type"],
           !type.localizedCaseInsensitiveContains("image") {
            return nil
        }

        guard let value = attributes["url"] ?? attributes["href"] else { return nil }
        return URL(string: value.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private func parseDate(_ value: String) -> Date? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let formatters: [DateFormatter] = {
            let rfc822 = DateFormatter()
            rfc822.locale = Locale(identifier: "en_US_POSIX")
            rfc822.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"

            let iso8601Fractional = ISO8601DateFormatter()
            iso8601Fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

            let iso8601 = ISO8601DateFormatter()
            iso8601.formatOptions = [.withInternetDateTime]

            return [rfc822]
        }()

        if let date = formatters.first?.date(from: trimmed) {
            return date
        }

        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso.date(from: trimmed) {
            return date
        }

        iso.formatOptions = [.withInternetDateTime]
        return iso.date(from: trimmed)
    }
}

extension String {
    func strippingHTML() -> String {
        replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
    }

    func firstHTMLImageURL() -> URL? {
        guard let regex = try? NSRegularExpression(
            pattern: #"<img[^>]+src=["']([^"']+)["']"#,
            options: [.caseInsensitive]
        ) else { return nil }

        let range = NSRange(startIndex..., in: self)
        guard let match = regex.firstMatch(in: self, range: range),
              match.numberOfRanges > 1,
              let srcRange = Range(match.range(at: 1), in: self) else { return nil }

        return URL(string: String(self[srcRange]))
    }
}
