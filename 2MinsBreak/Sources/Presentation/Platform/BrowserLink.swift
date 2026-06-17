import SwiftUI

#if os(iOS)
import SafariServices
#elseif os(macOS)
import AppKit
#endif

struct BrowserLink: View {
    let url: URL
    let title: String

    @State private var isPresentingSafari = false

    var body: some View {
        Button(title) {
            openURL()
        }
        #if os(iOS)
        .sheet(isPresented: $isPresentingSafari) {
            SafariView(url: url)
                .ignoresSafeArea()
        }
        #endif
    }

    private func openURL() {
        #if os(iOS)
        isPresentingSafari = true
        #elseif os(macOS)
        NSWorkspace.shared.open(url)
        #endif
    }
}

#if os(iOS)
private struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
#endif
