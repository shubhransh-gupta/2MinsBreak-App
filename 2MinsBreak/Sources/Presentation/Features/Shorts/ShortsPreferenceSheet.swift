import SwiftUI

struct ShortsPreferenceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedGenre: ShortsPreference.Genre

    let onApply: (ShortsPreference) -> Void

    init(
        preference: ShortsPreference,
        onApply: @escaping (ShortsPreference) -> Void
    ) {
        _selectedGenre = State(initialValue: preference.genre)
        self.onApply = onApply
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LiquidBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: 12)], spacing: 12) {
                            ForEach(ShortsPreference.Genre.allCases) { genre in
                                ShortsGenreChip(
                                    genre: genre,
                                    isSelected: selectedGenre == genre
                                ) {
                                    selectedGenre = genre
                                }
                            }
                        }
                        .padding()
                        .liquidGlass(cornerRadius: 26, glow: LiquidTheme.stopwatchOrange)

                        Button {
                            onApply(ShortsPreference(genre: selectedGenre))
                            dismiss()
                        } label: {
                            Label("Build My Shorts Feed", systemImage: "play.rectangle.on.rectangle")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(LiquidTheme.electricBlue)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Tune Shorts")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Shorts signal")
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(LiquidTheme.aqua)

            Text("Pick your reels genre")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("We’ll tune YouTube Shorts around this preference and keep loading more as you swipe.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))
        }
    }
}

private struct ShortsGenreChip: View {
    let genre: ShortsPreference.Genre
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: genre.systemImage)
                    .font(.headline)
                Text(genre.rawValue)
                    .font(.subheadline.weight(.semibold))
                Spacer(minLength: 0)
            }
            .padding(12)
            .foregroundStyle(isSelected ? .black : .white)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.white.opacity(isSelected ? 0 : 0.08))
                    .overlay {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [LiquidTheme.aqua, LiquidTheme.stopwatchOrange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? .clear : .white.opacity(0.12), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ShortsPreferenceSheet(preference: .default) { _ in }
}
