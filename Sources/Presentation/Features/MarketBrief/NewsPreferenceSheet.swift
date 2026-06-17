import SwiftUI

struct NewsPreferenceSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var selectedGenre: NewsPreference.Genre
    @State private var selectedLocation: NewsPreference.Location

    let onApply: (NewsPreference) -> Void

    init(
        preference: NewsPreference,
        onApply: @escaping (NewsPreference) -> Void
    ) {
        _selectedGenre = State(initialValue: preference.genre)
        _selectedLocation = State(initialValue: preference.location)
        self.onApply = onApply
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FuturisticBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header

                        preferenceSection(title: "Choose Signal", subtitle: "What type of news should your 60-word brief track?") {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                                ForEach(NewsPreference.Genre.allCases) { genre in
                                    PreferenceChip(
                                        title: genre.rawValue,
                                        systemImage: genre.systemImage,
                                        isSelected: selectedGenre == genre
                                    ) {
                                        selectedGenre = genre
                                    }
                                }
                            }
                        }

                        preferenceSection(title: "Anchor Location", subtitle: "Tune headlines to a preferred region.") {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                                ForEach(NewsPreference.Location.allCases) { location in
                                    PreferenceChip(
                                        title: location.rawValue,
                                        systemImage: location == .global ? "globe" : "location.fill",
                                        isSelected: selectedLocation == location
                                    ) {
                                        selectedLocation = location
                                    }
                                }
                            }
                        }

                        Button {
                            onApply(NewsPreference(genre: selectedGenre, location: selectedLocation))
                            dismiss()
                        } label: {
                            Label("Build My Brief", systemImage: "sparkles")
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
            .navigationTitle("Tune News")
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
            Text("News cockpit")
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(LiquidTheme.aqua)

            Text("Pick your signal and location")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("2MinsBreak will fetch a focused stream and compress every story into a quick brief.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))
        }
    }

    private func preferenceSection<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
            }

            content()
        }
        .padding()
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.14), lineWidth: 1)
        )
    }
}

private struct PreferenceChip: View {
    let title: String
    let systemImage: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.headline)
                Text(title)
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

struct FuturisticBackground: View {
    var body: some View {
        LiquidBackground()
    }
}

#Preview {
    NewsPreferenceSheet(preference: .default) { _ in }
}
