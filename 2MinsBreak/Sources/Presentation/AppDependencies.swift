import SwiftUI

final class AppDependencies {
    let fetchShortsUseCase: FetchShortsUseCase
    let fetchMarketBriefsUseCase: FetchMarketBriefsUseCase
    let fetchMemesUseCase: FetchMemesUseCase

    init(
        fetchShortsUseCase: FetchShortsUseCase = FetchShortsUseCase(repository: ShortsRepository()),
        fetchMarketBriefsUseCase: FetchMarketBriefsUseCase = FetchMarketBriefsUseCase(repository: MarketBriefRepository()),
        fetchMemesUseCase: FetchMemesUseCase = FetchMemesUseCase(repository: MemesRepository())
    ) {
        self.fetchShortsUseCase = fetchShortsUseCase
        self.fetchMarketBriefsUseCase = fetchMarketBriefsUseCase
        self.fetchMemesUseCase = fetchMemesUseCase
    }
}

private struct AppDependenciesKey: EnvironmentKey {
    static let defaultValue = AppDependencies()
}

extension EnvironmentValues {
    var appDependencies: AppDependencies {
        get { self[AppDependenciesKey.self] }
        set { self[AppDependenciesKey.self] = newValue }
    }
}
