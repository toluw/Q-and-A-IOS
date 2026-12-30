//
//  YoutubePlayerScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 07/07/2026.
//

import SwiftUI
import YouTubePlayerKit

struct AppYoutubePlayerView: View {

    let videoURLString: String
    let isDarkBackground: Bool

    @StateObject private var player: YouTubePlayer

    init(
        videoURLString: String,
        disableExternalLinks: Bool = true,
        isDarkBackground: Bool = false
    ) {
        
        print("VIDEO_URL => \(videoURLString)")
        
        self.videoURLString = videoURLString
        self.isDarkBackground = isDarkBackground

        // Configure the player to start playing as soon as it's ready,
        // rather than waiting for a manual `.play()` call.
        let parameters = YouTubePlayer.Parameters(
            autoPlay: true,
            showControls: true,
            showFullscreenButton: false
        )

        let configuration: YouTubePlayer.Configuration = disableExternalLinks
            ? YouTubePlayer.Configuration(openURLAction: .init { _, _ in })
            : YouTubePlayer.Configuration()

        let source = URL(string: videoURLString).flatMap { YouTubePlayer.Source(url: $0) }

        _player = StateObject(
            wrappedValue: YouTubePlayer(
                source: source,
                parameters: parameters,
                configuration: configuration
            )
        )
    }

    var body: some View {
        YouTubePlayerView(player) { state in
            switch state {
            case .idle:
                ProgressView()
                    .tint(isDarkBackground ? .white : nil)

            case .ready:
                EmptyView()

            case .error(let error):
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(isDarkBackground ? Color.white.opacity(0.7) : .secondary)
                    Text("Couldn't load video")
                        .font(.headline)
                        .foregroundColor(isDarkBackground ? .white : .primary)
                    Text(String(describing: error))
                        .font(.caption)
                        .foregroundStyle(isDarkBackground ? Color.white.opacity(0.7) : .secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
        }
        .aspectRatio(16 / 9, contentMode: .fit)
        .task {
            try? await player.play()
        }
    }
}

struct YoutubePlayerScreen: View {

    let videoURLString: String

    private let clipboardGuard = ClipboardGuard()

    @State private var showShareUnavailableToast = false

    init(videoURLString: String) {
        self.videoURLString = videoURLString
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack {
                Spacer()
                Spacer()

                AppYoutubePlayerView(
                    videoURLString: videoURLString,
                    disableExternalLinks: true,
                    isDarkBackground: true
                )

                Spacer()
                Spacer()
                Spacer()
            }
            if showShareUnavailableToast {
                VStack {
                    Spacer()
                    toastView
                        .padding(.bottom, 32)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarTitleDisplayMode(.inline)
        .compatibleNavigationBarBackground(.black)
        .compatibleNavigationBarColorScheme(.dark)
        .animation(.easeInOut(duration: 0.25), value: showShareUnavailableToast)
        .onReceive(NotificationCenter.default.publisher(for: .shareSheetSuppressed)) { _ in
            showShareUnavailableToast = true
            Task {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                showShareUnavailableToast = false
            }
        }
        .onAppear {
            clipboardGuard.start()
            ShareSheetSuppressor.installOnce()
            ShareSheetSuppressor.isActive = true
        }
        .onDisappear {
            clipboardGuard.stop()
            ShareSheetSuppressor.isActive = false
        }
    }

    private var toastView: some View {
        Text("Sharing isn't available for this video")
            .font(.subheadline)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(Color(white: 0.18))
            )
            .overlay(
                Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
    }
}

/*
 #Preview {
 YoutubePlayerScreen(url: "", player: 8)
 }
 */
 
