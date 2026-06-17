import SwiftUI

struct MarketBriefView: View {
    @Environment(\.appDependencies) private var dependencies
    @State private var viewModel: MarketBriefViewModel?
    @State private var isShowingPreferences = false

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    briefsContent(viewModel: viewModel)
                } else {
                    futuristicLoading
                }
            }
            .navigationTitle("Market Brief")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isShowingPreferences = true
                    } label: {
                        Label("Tune Feed", systemImage: "slider.horizontal.3")
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingPreferences) {
            if let viewModel {
                NewsPreferenceSheet(preference: viewModel.preference) { preference in
                    Task {
                        await viewModel.applyPreference(preference)
                    }
                }
            }
        }
        .task {
            if viewModel == nil {
                let model = MarketBriefViewModel(fetchMarketBriefsUseCase: dependencies.fetchMarketBriefsUseCase)
                viewModel = model
                isShowingPreferences = model.shouldAskForPreference
                await model.load()
            }
        }
    }

    @ViewBuilder
    private func briefsContent(viewModel: MarketBriefViewModel) -> some View {
        if viewModel.isLoading && viewModel.briefs.isEmpty {
            futuristicLoading
        } else if let error = viewModel.errorMessage, viewModel.briefs.isEmpty {
            ZStack {
                FuturisticBackground()
                ContentUnavailableView {
                    Label("Couldn't Load Briefs", systemImage: "newspaper")
                } description: {
                    Text(error)
                } actions: {
                    Button("Retry") {
                        Task { await viewModel.load() }
                    }
                    Button("Change Preferences") {
                        isShowingPreferences = true
                    }
                }
            }
        } else if viewModel.briefs.isEmpty {
            ZStack {
                FuturisticBackground()
                ContentUnavailableView("No Briefs", systemImage: "chart.line.uptrend.xyaxis")
            }
        } else {
            ZStack {
                FuturisticBackground()

                VStack(spacing: 0) {
                    compactFeedHeader(viewModel: viewModel)

                    newsPager(viewModel: viewModel)
                }
            }
        }
    }

    private var futuristicLoading: some View {
        ZStack {
            FuturisticBackground()
            VStack(spacing: 16) {
                ProgressView()
                    .tint(LiquidTheme.aqua)
                    .scaleEffect(1.2)
                Text("Scanning global signals…")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Compressing stories into 60-word briefs")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
            }
        }
    }

    private func feedHeader(preference: NewsPreference) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(preference.displayTitle, systemImage: preference.genre.systemImage)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .foregroundStyle(.black)
                    .background(
                        LinearGradient(
                            colors: [LiquidTheme.aqua, LiquidTheme.stopwatchOrange],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: Capsule()
                    )

                Spacer()

                Button {
                    isShowingPreferences = true
                } label: {
                    Image(systemName: "wand.and.stars")
                        .font(.headline)
                        .padding(10)
                        .foregroundStyle(LiquidTheme.aqua)
                        .background(.white.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
            }

            Text("Market Intelligence")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)

            Text("Image-first briefings tuned to your selected signal. Tap the wand to change genre or location.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.68))
        }
        .padding(18)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(.white.opacity(0.14), lineWidth: 1)
        )
    }

    private func compactFeedHeader(viewModel: MarketBriefViewModel) -> some View {
        HStack(spacing: 10) {
            Label(viewModel.preference.displayTitle, systemImage: viewModel.preference.genre.systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.black)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(
                    LinearGradient(
                        colors: [LiquidTheme.aqua, LiquidTheme.stopwatchOrange],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: Capsule()
                )

            Spacer()

            Text("\(viewModel.currentIndex + 1) / \(viewModel.briefs.count)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.68))

            Button {
                isShowingPreferences = true
            } label: {
                Image(systemName: "wand.and.stars")
                    .foregroundStyle(LiquidTheme.aqua)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.black.opacity(0.24))
    }

    private func newsPager(viewModel: MarketBriefViewModel) -> some View {
        ZStack {
            if viewModel.briefs.indices.contains(viewModel.currentIndex) {
                MarketBriefCard(brief: viewModel.briefs[viewModel.currentIndex])
                    .frame(maxWidth: 520)
                    .padding(.horizontal)
                    .id(viewModel.briefs[viewModel.currentIndex].id)
                    .transition(.asymmetric(insertion: .move(edge: .bottom), removal: .move(edge: .top)))
            }

            if viewModel.isLoadingMore {
                VStack {
                    Spacer()
                    ProgressView()
                        .tint(LiquidTheme.aqua)
                        .padding()
                        .liquidGlass(cornerRadius: 18)
                        .padding(.bottom, 24)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 45)
                .onEnded { value in
                    handleNewsDrag(value.translation.height, viewModel: viewModel)
                }
        )
        .focusable()
        .onKeyPress(.upArrow) {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
                viewModel.selectPrevious()
            }
            return .handled
        }
        .onKeyPress(.downArrow) {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
                viewModel.selectNext()
            }
            Task {
                await viewModel.loadMoreIfNeeded(currentItemIndex: viewModel.currentIndex)
            }
            return .handled
        }
    }

    private func handleNewsDrag(_ verticalTranslation: CGFloat, viewModel: MarketBriefViewModel) {
        let threshold: CGFloat = 90

        if verticalTranslation < -threshold {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.88)) {
                viewModel.selectNext()
            }
            Task {
                await viewModel.loadMoreIfNeeded(currentItemIndex: viewModel.currentIndex)
            }
        } else if verticalTranslation > threshold {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.88)) {
                viewModel.selectPrevious()
            }
        }
    }
}

#Preview {
    NavigationStack {
        MarketBriefView()
            .environment(\.appDependencies, AppDependencies())
    }
}
