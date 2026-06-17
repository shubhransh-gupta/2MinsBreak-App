import SwiftUI

enum AppSection: String, CaseIterable, Identifiable {
    case shorts = "Shorts"
    case marketBrief = "Market Brief"
    case memes = "Memes"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .shorts:
            return "play.rectangle.fill"
        case .marketBrief:
            return "chart.line.uptrend.xyaxis"
        case .memes:
            return "face.smiling"
        }
    }

    @ViewBuilder
    var destination: some View {
        switch self {
        case .shorts:
            ShortsView()
        case .marketBrief:
            MarketBriefView()
        case .memes:
            MemesView()
        }
    }
}
