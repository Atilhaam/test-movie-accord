//
//  YouTubeTrailerPlayer.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import SwiftUI
import WebKit

struct YouTubeTrailerPlayer: UIViewRepresentable {
    let trailer: YouTubeTrailer

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let player = WKWebView(frame: .zero, configuration: config)
        player.scrollView.isScrollEnabled = false
        var request = URLRequest(url: trailer.embedURL)
        if let bundleID = Bundle.main.bundleIdentifier {
            request.setValue("https://\(bundleID.lowercased())", forHTTPHeaderField: "Referer")
        }
        player.load(request)
        return player
    }

    func updateUIView(_ player: WKWebView, context: Context) {}
}
