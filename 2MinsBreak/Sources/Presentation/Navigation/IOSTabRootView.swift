import SwiftUI

struct IOSTabRootView: View {
    @State private var selection: AppSection = .shorts

    var body: some View {
        TabView(selection: $selection) {
            ForEach(AppSection.allCases) { section in
                section.destination
                    .tabItem {
                        Label(section.rawValue, systemImage: section.systemImage)
                    }
                    .tag(section)
            }
        }
        .tint(LiquidTheme.electricBlue)
        .background(LiquidBackground())
    }
}

#if os(iOS)
#Preview {
    IOSTabRootView()
}
#endif
