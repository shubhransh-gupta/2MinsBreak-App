import SwiftUI

struct ShortsView: View {
    @Environment(\.appDependencies) private var dependencies
    @State private var viewModel: ShortsViewModel?
    @State private var isShowingPreferences = false

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    shortsContent(viewModel: viewModel)
                } else {
                    ProgressView("Loading Shorts…")
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            .navigationTitle("Shorts")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isShowingPreferences = true
                    } label: {
                        Label("Tune Shorts", systemImage: "slider.horizontal.3")
                    }
                }
            }
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            #endif
        }
        .sheet(isPresented: $isShowingPreferences) {
            if let viewModel {
                ShortsPreferenceSheet(preference: viewModel.preference) { preference in
                    Task {
                        await viewModel.applyPreference(preference)
                    }
                }
            }
        }
        .task {
            if viewModel == nil {
                let model = ShortsViewModel(fetchShortsUseCase: dependencies.fetchShortsUseCase)
                viewModel = model
                isShowingPreferences = model.shouldAskForPreference
                await model.load()
            }
        }
    }

    @ViewBuilder
    private func shortsContent(viewModel: ShortsViewModel) -> some View {
        if viewModel.isLoading && viewModel.videos.isEmpty {
            ProgressView("Loading Shorts…")
                .tint(.white)
        } else if let error = viewModel.errorMessage, viewModel.videos.isEmpty {
            ContentUnavailableView {
                Label("Couldn't Load Shorts", systemImage: "wifi.exclamationmark")
            } description: {
                Text(error)
            } actions: {
                Button("Retry") {
                    Task { await viewModel.load() }
                }
            }
        } else if viewModel.videos.isEmpty {
            ContentUnavailableView("No Shorts", systemImage: "play.rectangle")
        } else {
            #if os(iOS)
            iosFeed(viewModel: viewModel)
            #elseif os(macOS)
            macFeed(viewModel: viewModel)
            #endif
        }
    }

    #if os(iOS)
    private func iosFeed(viewModel: ShortsViewModel) -> some View {
        ZStack {
            LiquidBackground()

            ScrollView(.vertical) {
                LazyVStack(spacing: 0) {
                    ForEach(Array(viewModel.videos.enumerated()), id: \.element.id) { index, video in
                        VStack {
                            ShortVideoCell(
                                video: video,
                                isMuted: Binding(
                                    get: { viewModel.isMuted },
                                    set: { viewModel.isMuted = $0 }
                                ),
                                isActive: viewModel.currentIndex == index
                            )
                            .frame(maxWidth: 430)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 22)

                            Text("\(index + 1) / \(viewModel.videos.count) · Swipe up/down")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.68))
                                .padding(.bottom, 12)
                        }
                        .frame(maxWidth: .infinity)
                        .containerRelativeFrame(.vertical)
                        .id(index)
                        .onAppear {
                            viewModel.currentIndex = index
                            Task {
                                await viewModel.loadMoreIfNeeded(currentItemIndex: index)
                            }
                        }
                    }

                    if viewModel.isLoadingMore {
                        ProgressView()
                            .tint(LiquidTheme.aqua)
                            .frame(maxWidth: .infinity)
                            .containerRelativeFrame(.vertical)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: Binding<Int?>(
                get: { viewModel.currentIndex },
                set: { newValue in
                    if let newValue {
                        viewModel.currentIndex = newValue
                    }
                }
            ))
            .scrollIndicators(.hidden)
        }
        .ignoresSafeArea(edges: .bottom)
    }
    #endif

    #if os(macOS)
    private func macFeed(viewModel: ShortsViewModel) -> some View {
        ZStack {
            LiquidBackground()

            if viewModel.videos.indices.contains(viewModel.currentIndex) {
                ShortVideoCell(
                    video: viewModel.videos[viewModel.currentIndex],
                    isMuted: Binding(
                        get: { viewModel.isMuted },
                        set: { viewModel.isMuted = $0 }
                    ),
                    isActive: true
                )
                .frame(maxWidth: 420)
                .frame(maxHeight: 680)
                .padding()
            }

            VStack {
                HStack {
                    Label(viewModel.preference.genre.rawValue, systemImage: viewModel.preference.genre.systemImage)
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

                    Button {
                        isShowingPreferences = true
                    } label: {
                        Image(systemName: "wand.and.stars")
                            .foregroundStyle(LiquidTheme.aqua)
                    }
                    .buttonStyle(.plain)
                }
                .padding()

                Spacer()
                HStack {
                    Text("\(viewModel.currentIndex + 1) / \(viewModel.videos.count)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                    Spacer()
                    Text("↑ ↓ to navigate · tap to mute")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .focusable()
        .onKeyPress(.upArrow) {
            viewModel.selectPrevious()
            return .handled
        }
        .onKeyPress(.downArrow) {
            viewModel.selectNext()
            Task {
                await viewModel.loadMoreIfNeeded(currentItemIndex: viewModel.currentIndex)
            }
            return .handled
        }
    }
    #endif
}

#Preview {
    NavigationStack {
        ShortsView()
            .environment(\.appDependencies, AppDependencies())
    }
}
