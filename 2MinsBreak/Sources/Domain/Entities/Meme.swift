import Foundation

struct Meme: Identifiable, Equatable, Hashable, Sendable {
    enum MediaKind: Sendable {
        case image
        case video
    }

    let id: String
    let title: String
    let mediaURL: URL
    let previewImageURL: URL?
    let mediaKind: MediaKind
    let hasAudio: Bool
    let upvoteCount: Int
    let postURL: URL
}
