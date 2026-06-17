import Foundation

struct ShortsPreference: Equatable, Hashable, Sendable {
    enum Genre: String, CaseIterable, Identifiable, Sendable {
        case comedy = "Comedy"
        case tech = "Tech"
        case finance = "Finance"
        case fitness = "Fitness"
        case travel = "Travel"
        case food = "Food"
        case gaming = "Gaming"
        case learning = "Learning"
        case motivation = "Motivation"
        case music = "Music"

        var id: String { rawValue }

        var searchQuery: String {
            switch self {
            case .comedy:
                return "#shorts funny comedy"
            case .tech:
                return "#shorts technology gadgets AI"
            case .finance:
                return "#shorts finance investing business"
            case .fitness:
                return "#shorts fitness workout health"
            case .travel:
                return "#shorts travel destinations"
            case .food:
                return "#shorts food recipes cooking"
            case .gaming:
                return "#shorts gaming gameplay"
            case .learning:
                return "#shorts facts education learning"
            case .motivation:
                return "#shorts motivation productivity"
            case .music:
                return "#shorts music performance"
            }
        }

        var systemImage: String {
            switch self {
            case .comedy:
                return "face.smiling"
            case .tech:
                return "cpu"
            case .finance:
                return "chart.line.uptrend.xyaxis"
            case .fitness:
                return "figure.run"
            case .travel:
                return "airplane"
            case .food:
                return "fork.knife"
            case .gaming:
                return "gamecontroller"
            case .learning:
                return "lightbulb"
            case .motivation:
                return "bolt"
            case .music:
                return "music.note"
            }
        }
    }

    var genre: Genre

    static let `default` = ShortsPreference(genre: .comedy)
}
