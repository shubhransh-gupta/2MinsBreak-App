import SwiftUI
import AVKit

struct MemeGridCell: View {
    let meme: Meme
    var isExpanded = false
    var isActive = true

    @State private var player: AVPlayer?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            mediaView
            .frame(minHeight: isExpanded ? 320 : 160, maxHeight: isExpanded ? .infinity : 280)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            Text(meme.title)
                .font(.subheadline)
                .lineLimit(2)
                .foregroundStyle(.white)

            HStack {
                Label("\(meme.upvoteCount)", systemImage: "arrow.up.circle.fill")
                    .font(.caption)
                    .foregroundStyle(LiquidTheme.warmGold)

                Spacer()

                ShareLink(item: meme.postURL) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(.caption)
                }
                .tint(LiquidTheme.aqua)
            }
        }
        .padding(10)
        .liquidGlass(cornerRadius: 18, glow: LiquidTheme.stopwatchOrange)
    }

    @ViewBuilder
    private var mediaView: some View {
        switch meme.mediaKind {
        case .image:
            CachedAsyncImage(url: meme.mediaURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                placeholder
            }
        case .video:
            ZStack(alignment: .topTrailing) {
                if let player {
                    VideoPlayer(player: player)
                        .onAppear {
                            if isActive {
                                player.play()
                            }
                        }
                        .onDisappear {
                            player.pause()
                        }
                } else if let previewImageURL = meme.previewImageURL {
                    CachedAsyncImage(url: previewImageURL) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        placeholder
                    }
                } else {
                    placeholder
                }

                Label(meme.hasAudio ? "Video with audio" : "Video", systemImage: meme.hasAudio ? "speaker.wave.2.fill" : "play.rectangle.fill")
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .foregroundStyle(.white)
                    .background(LiquidTheme.ocean.opacity(0.78), in: Capsule())
                    .overlay(
                        Capsule()
                            .strokeBorder(LiquidTheme.aqua.opacity(0.35), lineWidth: 1)
                    )
                    .padding(8)
            }
            .task(id: meme.mediaURL) {
                if player == nil {
                    let newPlayer = AVPlayer(url: meme.mediaURL)
                    newPlayer.isMuted = false
                    player = newPlayer
                    if isActive {
                        newPlayer.play()
                    }
                }
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    player?.play()
                } else {
                    player?.pause()
                }
            }
        }
    }

    private var placeholder: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(LiquidTheme.surfaceGradient)
            .overlay {
                ProgressView()
                    .tint(LiquidTheme.aqua)
            }
    }
}
