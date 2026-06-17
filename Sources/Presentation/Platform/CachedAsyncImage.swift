import SwiftUI

#if os(macOS)
import AppKit
#endif

struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    let url: URL
    @ViewBuilder let content: (Image) -> Content
    @ViewBuilder let placeholder: () -> Placeholder

    @State private var loadedImage: Image?
    @State private var isLoading = false

    var body: some View {
        Group {
            if let loadedImage {
                content(loadedImage)
            } else {
                placeholder()
                    .task(id: url) {
                        await loadImage()
                    }
            }
        }
    }

    @MainActor
    private func loadImage() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        if let cached = ImageMemoryCache.shared.imageData(for: url) {
            if let image = makeImage(from: cached) {
                loadedImage = image
                return
            }
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode),
                  let image = makeImage(from: data) else { return }

            ImageMemoryCache.shared.store(data, for: url)
            loadedImage = image
        } catch {
            return
        }
    }

    private func makeImage(from data: Data) -> Image? {
        #if os(iOS)
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
        #elseif os(macOS)
        guard let nsImage = NSImage(data: data) else { return nil }
        return Image(nsImage: nsImage)
        #endif
    }
}

#if os(iOS)
import UIKit
#endif
