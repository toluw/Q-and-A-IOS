//
//  ForumProfileImageView.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import SwiftUI

struct ForumProfileImageView: View {
    var imageUrl: String? = UserSettings.profileImage
    var size: CGFloat = 32

    private var trimmedImageUrl: String? {
        let trimmed = imageUrl?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty == false) ? trimmed : nil
    }

    var body: some View {
        if let trimmedImageUrl {
            LoadCircularImageView(url: trimmedImageUrl, width: size, height: size)
        } else {
            Image("default_profile")
                .resizable()
                .renderingMode(.original)
                .scaledToFit()
                .frame(width: size, height: size)
                .clipShape(Circle())
        }
    }
}

#Preview {
    ForumProfileImageView()
}
