import Foundation

struct NewsPreference: Equatable, Hashable, Sendable {
    enum Genre: String, CaseIterable, Identifiable, Sendable {
        case markets = "Markets"
        case finance = "Finance"
        case technology = "Technology"
        case startups = "Startups"
        case crypto = "Crypto"
        case globalBusiness = "Global Business"

        var id: String { rawValue }

        var searchQuery: String {
            switch self {
            case .markets:
                return "stock market business"
            case .finance:
                return "finance economy business"
            case .technology:
                return "technology business AI"
            case .startups:
                return "startups venture funding"
            case .crypto:
                return "cryptocurrency markets"
            case .globalBusiness:
                return "global business markets"
            }
        }

        var systemImage: String {
            switch self {
            case .markets:
                return "chart.line.uptrend.xyaxis"
            case .finance:
                return "banknote"
            case .technology:
                return "cpu"
            case .startups:
                return "paperplane"
            case .crypto:
                return "bitcoinsign.circle"
            case .globalBusiness:
                return "globe"
            }
        }
    }

    enum Location: String, CaseIterable, Identifiable, Sendable {
        case india = "India"
        case unitedStates = "United States"
        case unitedKingdom = "United Kingdom"
        case europe = "Europe"
        case singapore = "Singapore"
        case global = "Global"

        var id: String { rawValue }

        var querySuffix: String {
            switch self {
            case .global:
                return ""
            default:
                return rawValue
            }
        }

        var googleNewsLocale: (hl: String, gl: String, ceid: String) {
            switch self {
            case .india:
                return ("en-IN", "IN", "IN:en")
            case .unitedStates:
                return ("en-US", "US", "US:en")
            case .unitedKingdom:
                return ("en-GB", "GB", "GB:en")
            case .europe:
                return ("en-GB", "GB", "GB:en")
            case .singapore:
                return ("en-SG", "SG", "SG:en")
            case .global:
                return ("en-US", "US", "US:en")
            }
        }
    }

    var genre: Genre
    var location: Location

    static let `default` = NewsPreference(genre: .markets, location: .india)

    var displayTitle: String {
        "\(genre.rawValue) · \(location.rawValue)"
    }

    var searchQuery: String {
        [genre.searchQuery, location.querySuffix]
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
