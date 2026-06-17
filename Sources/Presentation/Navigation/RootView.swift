import SwiftUI

struct RootView: View {
    var body: some View {
        Group {
            #if os(iOS)
            IOSTabRootView()
            #elseif os(macOS)
            MacSidebarRootView()
            #endif
        }
        .liquidAppChrome()
    }
}

#Preview {
    RootView()
}
