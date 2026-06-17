import SwiftUI

@MainActor
@Observable
final class MemesViewModel {
    private(set) var memes: [Meme] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?
    var currentIndex = 0
    var canLoadMore: Bool { nextPageToken != nil }

    private let fetchMemesUseCase: FetchMemesUseCase
    private var nextPageToken: String?
    private var seenMemeIDs: Set<String>

    init(fetchMemesUseCase: FetchMemesUseCase) {
        self.fetchMemesUseCase = fetchMemesUseCase
        seenMemeIDs = Set(UserDefaults.standard.stringArray(forKey: Self.seenMemeIDsKey) ?? [])
    }

    func load() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        do {
            let page = try await fetchMemesUseCase.execute()
            memes = unseenOrResetSeenCache(for: page.values)
            nextPageToken = page.nextToken
            currentIndex = min(currentIndex, max(memes.count - 1, 0))

            if memes.count < 6 {
                await loadMore()
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func selectNext() {
        guard !memes.isEmpty else { return }
        currentIndex = min(currentIndex + 1, memes.count - 1)
    }

    func selectPrevious() {
        guard !memes.isEmpty else { return }
        currentIndex = max(currentIndex - 1, 0)
    }

    func loadMoreIfNeeded(currentItemIndex: Int) async {
        guard currentItemIndex >= memes.count - 1 else { return }
        await loadMore()
    }

    func loadMore() async {
        guard !isLoadingMore, let nextPageToken else { return }
        isLoadingMore = true

        do {
            var token: String? = nextPageToken
            var appendedCount = 0
            var attempts = 0
            var fallbackMemes: [Meme] = []

            while let currentToken = token, appendedCount == 0, attempts < 5 {
                let page = try await fetchMemesUseCase.execute(pageToken: currentToken)
                fallbackMemes = page.values
                appendedCount = appendUnique(filterUnseen(page.values))
                token = page.nextToken
                attempts += 1
            }

            if appendedCount == 0, !fallbackMemes.isEmpty {
                clearSeenMemeIDs()
                appendUnique(fallbackMemes)
            }

            self.nextPageToken = token
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoadingMore = false
    }

    @discardableResult
    private func appendUnique(_ newMemes: [Meme]) -> Int {
        let existingIDs = Set(memes.map(\.id))
        let uniqueMemes = newMemes.filter { !existingIDs.contains($0.id) }
        memes.append(contentsOf: uniqueMemes)
        return uniqueMemes.count
    }

    func markSeen(_ meme: Meme) {
        seenMemeIDs.insert(meme.id)
        saveSeenMemeIDs()
    }

    private func filterUnseen(_ newMemes: [Meme]) -> [Meme] {
        newMemes.filter { !seenMemeIDs.contains($0.id) }
    }

    private func unseenOrResetSeenCache(for newMemes: [Meme]) -> [Meme] {
        let unseenMemes = filterUnseen(newMemes)
        guard unseenMemes.isEmpty, !newMemes.isEmpty else {
            return unseenMemes
        }

        clearSeenMemeIDs()
        return newMemes
    }

    private func clearSeenMemeIDs() {
        seenMemeIDs.removeAll()
        UserDefaults.standard.removeObject(forKey: Self.seenMemeIDsKey)
    }

    private func saveSeenMemeIDs() {
        let cappedIDs = Array(seenMemeIDs.suffix(1_500))
        seenMemeIDs = Set(cappedIDs)
        UserDefaults.standard.set(cappedIDs, forKey: Self.seenMemeIDsKey)
    }

    private static let seenMemeIDsKey = "memes.seenIDs"
}
