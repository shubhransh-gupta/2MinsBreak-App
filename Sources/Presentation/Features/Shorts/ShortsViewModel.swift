import SwiftUI

@MainActor
@Observable
final class ShortsViewModel {
    private(set) var videos: [ShortVideo] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?
    var currentIndex = 0
    var isMuted = true
    var preference: ShortsPreference
    var shouldAskForPreference: Bool
    var canLoadMore: Bool { nextPageToken != nil }

    private let fetchShortsUseCase: FetchShortsUseCase
    private var nextPageToken: String?

    init(fetchShortsUseCase: FetchShortsUseCase) {
        self.fetchShortsUseCase = fetchShortsUseCase
        preference = Self.savedPreference()
        shouldAskForPreference = !UserDefaults.standard.bool(forKey: Self.didChoosePreferenceKey)
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        do {
            let page = try await fetchShortsUseCase.execute(preference: preference)
            videos = page.values
            nextPageToken = page.nextToken
            currentIndex = 0
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func selectNext() {
        guard !videos.isEmpty else { return }
        currentIndex = min(currentIndex + 1, videos.count - 1)
    }

    func selectPrevious() {
        guard !videos.isEmpty else { return }
        currentIndex = max(currentIndex - 1, 0)
    }

    func loadMoreIfNeeded(currentItemIndex: Int) async {
        guard currentItemIndex >= videos.count - 4 else { return }
        await loadMore()
    }

    func loadMore() async {
        guard !isLoadingMore, let nextPageToken else { return }
        isLoadingMore = true

        do {
            let page = try await fetchShortsUseCase.execute(
                preference: preference,
                pageToken: nextPageToken
            )
            appendUnique(page.values)
            self.nextPageToken = page.nextToken
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoadingMore = false
    }

    private func appendUnique(_ newVideos: [ShortVideo]) {
        let existingIDs = Set(videos.map(\.id))
        videos.append(contentsOf: newVideos.filter { !existingIDs.contains($0.id) })
    }

    func applyPreference(_ preference: ShortsPreference) async {
        self.preference = preference
        shouldAskForPreference = false
        save(preference: preference)
        videos = []
        nextPageToken = nil
        currentIndex = 0
        await load()
    }

    private func save(preference: ShortsPreference) {
        UserDefaults.standard.set(preference.genre.rawValue, forKey: Self.genreKey)
        UserDefaults.standard.set(true, forKey: Self.didChoosePreferenceKey)
    }

    private static func savedPreference() -> ShortsPreference {
        let genre = UserDefaults.standard.string(forKey: genreKey)
            .flatMap(ShortsPreference.Genre.init(rawValue:)) ?? .comedy
        return ShortsPreference(genre: genre)
    }

    private static let genreKey = "shorts.genre"
    private static let didChoosePreferenceKey = "shorts.didChoosePreference"
}
