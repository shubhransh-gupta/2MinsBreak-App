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
            memes = filterUnseen(page.values)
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
        guard currentItemIndex >= memes.count - 4 else { return }
        await loadMore()
    }

    func loadMore() async {
        guard !isLoadingMore, let nextPageToken else { return }
        isLoadingMore = true

        do {
            let page = try await fetchMemesUseCase.execute(pageToken: nextPageToken)
            appendUnique(filterUnseen(page.values))
            self.nextPageToken = page.nextToken
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoadingMore = false
    }

    private func appendUnique(_ newMemes: [Meme]) {
        let existingIDs = Set(memes.map(\.id))
        memes.append(contentsOf: newMemes.filter { !existingIDs.contains($0.id) })
    }

    func markSeen(_ meme: Meme) {
        seenMemeIDs.insert(meme.id)
        saveSeenMemeIDs()
    }

    private func filterUnseen(_ newMemes: [Meme]) -> [Meme] {
        newMemes.filter { !seenMemeIDs.contains($0.id) }
    }

    private func saveSeenMemeIDs() {
        let cappedIDs = Array(seenMemeIDs.suffix(1_500))
        seenMemeIDs = Set(cappedIDs)
        UserDefaults.standard.set(cappedIDs, forKey: Self.seenMemeIDsKey)
    }

    private static let seenMemeIDsKey = "memes.seenIDs"
}
