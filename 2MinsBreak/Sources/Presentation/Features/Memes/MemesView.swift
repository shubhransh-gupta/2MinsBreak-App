import SwiftUI

struct MemesView: View {
    @Environment(\.appDependencies) private var dependencies
    @State private var viewModel: MemesViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    memesContent(viewModel: viewModel)
                } else {
                    ProgressView("Loading memes…")
                }
            }
            .navigationTitle("Memes")
        }
        .task {
            if viewModel == nil {
                let model = MemesViewModel(fetchMemesUseCase: dependencies.fetchMemesUseCase)
                viewModel = model
                await model.load()
            }
        }
    }

    @ViewBuilder
    private func memesContent(viewModel: MemesViewModel) -> some View {
        if viewModel.isLoading && viewModel.memes.isEmpty {
            ProgressView("Loading memes…")
        } else if let error = viewModel.errorMessage, viewModel.memes.isEmpty {
            ContentUnavailableView {
                Label("Couldn't Load Memes", systemImage: "face.smiling")
            } description: {
                Text(error)
            } actions: {
                Button("Retry") {
                    Task { await viewModel.load() }
                }
            }
        } else if viewModel.memes.isEmpty {
            ContentUnavailableView("No Memes", systemImage: "face.smiling")
        } else {
            ZStack {
                LiquidBackground()

                ScrollView(.vertical) {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(viewModel.memes.enumerated()), id: \.element.id) { index, meme in
                            VStack(spacing: 12) {
                                MemeGridCell(
                                    meme: meme,
                                    isExpanded: true,
                                    isActive: viewModel.currentIndex == index
                                )
                                .frame(maxWidth: 460)

                                Text("\(index + 1) / \(viewModel.memes.count) · Swipe up/down")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.white.opacity(0.68))
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .containerRelativeFrame(.vertical)
                            .id(index)
                            .onAppear {
                                viewModel.currentIndex = index
                                viewModel.markSeen(meme)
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
        }
    }
}

#Preview {
    NavigationStack {
        MemesView()
            .environment(\.appDependencies, AppDependencies())
    }
}
