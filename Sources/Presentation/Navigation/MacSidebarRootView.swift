import SwiftUI

struct MacSidebarRootView: View {
    @State private var selection: AppSection? = .shorts

    var body: some View {
        NavigationSplitView {
            List(AppSection.allCases, selection: $selection) { section in
                Label(section.rawValue, systemImage: section.systemImage)
                    .foregroundStyle(selection == section ? LiquidTheme.aqua : .primary)
                    .tag(section)
            }
            .navigationTitle("2MinsBreak")
            .navigationSplitViewColumnWidth(min: 200, ideal: 220)
            .scrollContentBackground(.hidden)
            .background(LiquidBackground())
        } detail: {
            if let selection {
                selection.destination
            } else {
                ZStack {
                    LiquidBackground()
                    ContentUnavailableView(
                        "Select a Section",
                        systemImage: "sidebar.left",
                        description: Text("Choose Shorts, Market Brief, or Memes from the sidebar.")
                    )
                }
            }
        }
    }
}

#if os(macOS)
#Preview {
    MacSidebarRootView()
}
#endif
