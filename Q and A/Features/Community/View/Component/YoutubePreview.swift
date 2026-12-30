//
//  YoutubePreview.swift
//  Q and A
//
//  Created by GIGL-PC on 29/12/2026.
//

import SwiftUI

struct YoutubePreview: View {

    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            VStack(spacing: 0) {
                thumbnailStage
                footerBar
            }
            .background(Color(hex: "#F8F8FA"))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color(hex: "#E6E6EA"), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 3)
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(YoutubePreviewButtonStyle())
        .accessibilityLabel("YouTube video")
        .accessibilityHint("Tap to watch video in-app")
    }

    private var thumbnailStage: some View {
        Color.clear
            .aspectRatio(16 / 9, contentMode: .fit)
            .overlay {
                ZStack {
                    // Layered dark cinema backdrop
                    LinearGradient(
                        colors: [
                            Color(hex: "#1E1E24"),
                            Color(hex: "#121217"),
                            Color(hex: "#1B1114")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Soft crimson radial spotlight behind the play button
                    RadialGradient(
                        colors: [
                            Color(hex: "#FF0000").opacity(0.24),
                            Color(hex: "#FF0000").opacity(0.06),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 6,
                        endRadius: 130
                    )

                    // Subtle decorative diagonal sheen
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.06),
                            Color.clear,
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .center
                    )

                    // Centered YouTube-style play badge
                    playBadge
                }
            }
            .overlay(alignment: .topTrailing) {
                HStack(spacing: 4) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color(hex: "#FF3B30"))

                    Text("YouTube")
                        .font(AppFont.semi_bold(11))
                        .foregroundColor(.white.opacity(0.92))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.55))
                )
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.12), lineWidth: 0.5)
                )
                .padding(10)
            }
            .overlay(alignment: .bottom) {
                playerProgressAccent
            }
            .clipped()
    }

    private var playBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Color(hex: "#FF0000").opacity(0.22))
                .frame(width: 76, height: 54)

            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#FF1E1E"),
                            Color(hex: "#CC0000")
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 64, height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.22), lineWidth: 0.75)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 4)

            Image(systemName: "play.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .offset(x: 1.5)
        }
    }

    private var playerProgressAccent: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.white.opacity(0.22))

                Rectangle()
                    .fill(Color(hex: "#FF0000"))
                    .frame(width: geometry.size.width * 0.28)
            }
        }
        .frame(height: 3)
    }

    private var footerBar: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(hex: "#FF0000").opacity(0.10))
                    .frame(width: 34, height: 34)

                Image(systemName: "play.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: "#E52D27"))
                    .offset(x: 1)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("YouTube Video")
                    .font(AppFont.semi_bold(13))
                    .foregroundColor(Color(hex: "#1A1A18"))
                    .lineLimit(1)

                Text("Tap to watch in-app")
                    .font(AppFont.regular(12))
                    .foregroundColor(Color(hex: "#6E6E73"))
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            ZStack {
                Circle()
                    .fill(Color.black.opacity(0.05))
                    .frame(width: 28, height: 28)

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Color(hex: "#5F5E5A"))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(hex: "#F8F8FA"))
    }
}

private struct YoutubePreviewButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    VStack {
        YoutubePreview(onClick: {})
    }
    .padding()
    .background(Color.white)
}
