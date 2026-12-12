//
//  InputField.swift
//  Q and A
//
//  Created by GIGL-PC on 12/12/2026.
//

import Foundation
import SwiftUI


func selectionLabel(_ value: String) -> some View {
    HStack(spacing: 12) {
        Text(value)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        Spacer(minLength: 0)
        Image(systemName: "chevron.down")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.gray)
    }
    .frame(maxWidth: .infinity, minHeight: 28)
    .contentShape(Rectangle())
}

func outlinedField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
    content()
        .font(AppFont.regular(18))
        .padding(.horizontal, 16)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.gray.opacity(0.7), lineWidth: 1)
        }
        .overlay(alignment: .topLeading) {
            Text(title)
                .font(AppFont.regular(14))
                .foregroundStyle(.gray)
                .padding(.horizontal, 4)
                .background(Color.white)
                .offset(x: 12, y: -10)
        }
}
