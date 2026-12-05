//
//  ForumStatusView.swift
//  Q and A
//
//  Created by GIGL-PC on 05/12/2026.
//

import SwiftUI

struct ForumStatusView: View {
    
    let colour: String
    let content: String

    private var tagColor: Color {
        Color(hex: colour)
    }

    var body: some View {
        Text(content)
            .font(AppFont.regular(12))
            .foregroundStyle(tagColor)
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(tagColor.opacity(0.2), in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    ForumStatusView(colour: "3A4589", content: "Education")
}
