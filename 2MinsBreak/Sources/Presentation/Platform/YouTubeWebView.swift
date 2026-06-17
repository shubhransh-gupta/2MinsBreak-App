import SwiftUI
import WebKit

struct YouTubeWebView: View {
    let videoID: String
    @Binding var isMuted: Bool
    var isActive: Bool

    var body: some View {
        YouTubeWebViewRepresentable(videoID: videoID, isMuted: isMuted, isActive: isActive)
            .onTapGesture {
                isMuted.toggle()
            }
    }
}

// MARK: - Representable

private struct YouTubeWebViewRepresentable {
    let videoID: String
    let isMuted: Bool
    let isActive: Bool
}

#if os(iOS)
extension YouTubeWebViewRepresentable: UIViewRepresentable {
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.scrollView.isScrollEnabled = false
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.isInspectable = true
        webView.navigationDelegate = context.coordinator
        context.coordinator.webView = webView
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.update(
            webView: webView,
            videoID: videoID,
            isMuted: isMuted,
            isActive: isActive
        )
    }
}
#elseif os(macOS)
extension YouTubeWebViewRepresentable: NSViewRepresentable {
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.setValue(false, forKey: "drawsBackground")
        webView.setValue(true, forKey: "drawsTransparentBackground")
        webView.navigationDelegate = context.coordinator
        context.coordinator.webView = webView
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        context.coordinator.update(
            webView: webView,
            videoID: videoID,
            isMuted: isMuted,
            isActive: isActive
        )
    }
}
#endif

// MARK: - Coordinator

private final class Coordinator: NSObject, WKNavigationDelegate {
    weak var webView: WKWebView?

    private var loadedVideoID: String?
    private var loadedMuted: Bool?
    private var loadedActive: Bool?
    private var desiredMuted = true

    func update(webView: WKWebView, videoID: String, isMuted: Bool, isActive: Bool) {
        desiredMuted = isMuted

        guard isActive else {
            if loadedActive != false {
                webView.loadHTMLString(
                    "<html><body style='margin:0;background:#000'></body></html>",
                    baseURL: nil
                )
                loadedVideoID = nil
                loadedMuted = nil
                loadedActive = false
            }
            return
        }

        let videoChanged = loadedVideoID != videoID
        let muteChanged = loadedMuted != isMuted
        let becameActive = loadedActive != true

        guard videoChanged || muteChanged || becameActive else { return }

        if videoChanged || becameActive {
            loadedVideoID = videoID
            loadedMuted = isMuted
            loadedActive = true
            let html = Self.playerHTML(videoID: videoID, isMuted: isMuted)
            webView.loadHTMLString(html, baseURL: URL(string: "https://www.youtube-nocookie.com"))
        } else if muteChanged {
            loadedMuted = isMuted
            applyMuteState(in: webView, isMuted: isMuted)
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        applyMuteState(in: webView, isMuted: desiredMuted)
    }

    private func applyMuteState(in webView: WKWebView, isMuted: Bool) {
        let command = isMuted ? "mute" : "unMute"
        let js = """
        setTimeout(function() {
          var iframe = document.querySelector('iframe');
          if (iframe && iframe.contentWindow) {
            iframe.contentWindow.postMessage('{"event":"command","func":"\(command)","args":[]}', '*');
          }
        }, 450);
        """
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    private static func playerHTML(videoID: String, isMuted: Bool) -> String {
        let mute = isMuted ? "1" : "0"
        return """
        <!DOCTYPE html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
            <style>
                * { margin: 0; padding: 0; box-sizing: border-box; }
                html, body { width: 100%; height: 100%; background: #000; overflow: hidden; }
                body { position: fixed; inset: 0; }
                .player {
                    position: fixed;
                    inset: 0;
                    width: 100vw;
                    height: 100vh;
                    overflow: hidden;
                    background: #000;
                }
                iframe {
                    display: block;
                    width: 100%;
                    height: 100%;
                    border: 0;
                }
            </style>
        </head>
        <body>
            <div class="player">
                <iframe
                    src="https://www.youtube-nocookie.com/embed/\(videoID)?autoplay=1&mute=\(mute)&playsinline=1&loop=1&playlist=\(videoID)&controls=1&modestbranding=1&rel=0&enablejsapi=1&origin=https://www.youtube.com"
                    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
                    allowfullscreen>
                </iframe>
            </div>
        </body>
        </html>
        """
    }
}
