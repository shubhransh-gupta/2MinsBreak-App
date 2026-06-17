import Foundation

struct ShortVideo: Identifiable, Equatable, Hashable, Sendable {
    let id: String
    let title: String
    let channelName: String
    let thumbnailURL: URL?

    var embedURL: URL {
        URL(string: "https://www.youtube.com/embed/\(id)?autoplay=1&mute=1&loop=1&playlist=\(id)&playsinline=1&controls=0&modestbranding=1&rel=0")!
    }
}
