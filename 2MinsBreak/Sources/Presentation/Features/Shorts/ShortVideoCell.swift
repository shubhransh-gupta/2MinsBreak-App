import SwiftUI

struct ShortVideoCell: View {
    let video: ShortVideo
    @Binding var isMuted: Bool
    let isActive: Bool

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Color.black

            if let thumbnailURL = video.thumbnailURL {
                CachedAsyncImage(url: thumbnailURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.black
                }
                .opacity(isActive ? 0 : 1)
            }

            YouTubeWebView(videoID: video.id, isMuted: $isMuted, isActive: isActive)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel("YouTube short: \(video.title)")

            VStack(alignment: .leading, spacing: 8) {
                Text(video.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)

                Text(video.channelName)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))

                HStack(spacing: 6) {
                    Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    Text(isMuted ? "Tap to unmute" : "Tap to mute")
                }
                .font(.caption)
                .foregroundStyle(LiquidTheme.aqua.opacity(0.85))
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [
                        .clear,
                        LiquidTheme.ocean.opacity(0.52),
                        LiquidTheme.ink.opacity(0.86),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .liquidGlass(cornerRadius: 28, glow: LiquidTheme.aqua)
    }
}
