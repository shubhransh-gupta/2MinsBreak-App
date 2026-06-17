import SwiftUI

@MainActor
@Observable
final class MarketBriefViewModel {
    private(set) var briefs: [NewsBrief] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?
    var preference: NewsPreference
    var shouldAskForPreference: Bool
    var currentIndex = 0
    var canLoadMore: Bool { nextPageToken != nil }

    private let fetchMarketBriefsUseCase: FetchMarketBriefsUseCase
    private var nextPageToken: String?

    init(fetchMarketBriefsUseCase: FetchMarketBriefsUseCase) {
        self.fetchMarketBriefsUseCase = fetchMarketBriefsUseCase
        preference = Self.savedPreference()
        shouldAskForPreference = !UserDefaults.standard.bool(forKey: Self.didChoosePreferenceKey)
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        do {
            let page = try await fetchMarketBriefsUseCase.execute(preference: preference)
            briefs = page.values
            nextPageToken = page.nextToken
            currentIndex = min(currentIndex, max(briefs.count - 1, 0))
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func applyPreference(_ preference: NewsPreference) async {
        self.preference = preference
        shouldAskForPreference = false
        currentIndex = 0
        save(preference: preference)
        await load()
    }

    func selectNext() {
        guard !briefs.isEmpty else { return }
        currentIndex = min(currentIndex + 1, briefs.count - 1)
    }

    func selectPrevious() {
        guard !briefs.isEmpty else { return }
        currentIndex = max(currentIndex - 1, 0)
    }

    func loadMoreIfNeeded(currentItemIndex: Int) async {
        guard currentItemIndex >= briefs.count - 1 else { return }
        await loadMore()
    }

    func loadMore() async {
        guard !isLoadingMore, let nextPageToken else { return }
        isLoadingMore = true

        do {
            var token: String? = nextPageToken
            var appendedCount = 0
            var attempts = 0

            while let currentToken = token, appendedCount == 0, attempts < 3 {
                let page = try await fetchMarketBriefsUseCase.execute(
                    preference: preference,
                    pageToken: currentToken
                )
                appendedCount = appendUnique(page.values)
                token = page.nextToken
                attempts += 1
            }

            self.nextPageToken = token
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoadingMore = false
    }

    private func save(preference: NewsPreference) {
        UserDefaults.standard.set(preference.genre.rawValue, forKey: Self.genreKey)
        UserDefaults.standard.set(preference.location.rawValue, forKey: Self.locationKey)
        UserDefaults.standard.set(true, forKey: Self.didChoosePreferenceKey)
    }

    private static func savedPreference() -> NewsPreference {
        let defaults = UserDefaults.standard
        let genre = defaults.string(forKey: genreKey)
            .flatMap(NewsPreference.Genre.init(rawValue:)) ?? .markets
        let location = defaults.string(forKey: locationKey)
            .flatMap(NewsPreference.Location.init(rawValue:)) ?? .india

        return NewsPreference(genre: genre, location: location)
    }

    private static let genreKey = "marketBrief.genre"
    private static let locationKey = "marketBrief.location"
    private static let didChoosePreferenceKey = "marketBrief.didChoosePreference"

    @discardableResult
    private func appendUnique(_ newBriefs: [NewsBrief]) -> Int {
        let existingIDs = Set(briefs.map(\.id))
        let uniqueBriefs = newBriefs.filter { !existingIDs.contains($0.id) }
        briefs.append(contentsOf: uniqueBriefs)
        return uniqueBriefs.count
    }
}
