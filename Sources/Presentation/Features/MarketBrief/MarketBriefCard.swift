import SwiftUI

struct MarketBriefCard: View {
    let brief: NewsBrief

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            newsImage
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(alignment: .topLeading) {
                    Text(brief.sourceName)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .foregroundStyle(.white)
                        .background(.black.opacity(0.55), in: Capsule())
                        .padding(12)
                }

            VStack(alignment: .leading, spacing: 12) {
                Text(brief.title)
                    .font(.headline.weight(.semibold))
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.white)

                Text(brief.summary)
                    .font(.body)
                    .foregroundStyle(.white.opacity(0.72))
                    .multilineTextAlignment(.leading)

                HStack {
                    if let publishedAt = brief.publishedAt {
                        Text(publishedAt, style: .relative)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                    }

                    Spacer()

                    BrowserLink(url: brief.articleURL, title: "Read Full Story")
                        .buttonStyle(.borderedProminent)
                        .tint(LiquidTheme.electricBlue)
                }
            }
            .padding()
            .background(LiquidTheme.surfaceGradient)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            LiquidTheme.aqua.opacity(0.64),
                            .white.opacity(0.16),
                            LiquidTheme.stopwatchOrange.opacity(0.40),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: LiquidTheme.aqua.opacity(0.18), radius: 24, x: 0, y: 12)
    }

    @ViewBuilder
    private var newsImage: some View {
        if let imageURL = brief.imageURL {
            CachedAsyncImage(url: imageURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                imagePlaceholder
            }
        } else {
            imagePlaceholder
        }
    }

    private var imagePlaceholder: some View {
        ZStack {
            LinearGradient(
                colors: [
                    LiquidTheme.aqua.opacity(0.48),
                    LiquidTheme.stopwatchOrange.opacity(0.28),
                    LiquidTheme.ink.opacity(0.35),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "newspaper.fill")
                .font(.system(size: 44))
                .foregroundStyle(.white.opacity(0.75))
        }
    }
}
