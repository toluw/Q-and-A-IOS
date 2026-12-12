//
//  TextInputField.swift
//  Q and A
//
//  Created by GIGL-PC on 12/12/2026.
//

import SwiftUI

struct TextInputField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let isRequired: Bool
    let isMultiline: Bool
    let minHeight: CGFloat
    let showsClearButton: Bool

    @FocusState private var isFocused: Bool

    init(
        title: String,
        text: Binding<String>,
        placeholder: String = "",
        isRequired: Bool = false,
        isMultiline: Bool = true,
        minHeight: CGFloat? = nil,
        showsClearButton: Bool = true
    ) {
        self.title = title
        self._text = text
        self.placeholder = placeholder
        self.isRequired = isRequired
        self.isMultiline = isMultiline
        self.minHeight = minHeight ?? (isMultiline ? 128 : 46)
        self.showsClearButton = showsClearButton
    }

    private var accessibilityFieldLabel: String {
        isRequired ? "\(title), required" : title
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(title)
                    .font(AppFont.regular(14))
                    .foregroundStyle(Color.black)

                if isRequired {
                    Text("*")
                        .font(AppFont.regular(14))
                        .foregroundStyle(Color("SecColor"))
                        .accessibilityHidden(true)
                }
            }

            HStack(alignment: isMultiline ? .top : .center, spacing: 8) {
                inputControl
                    .frame(maxWidth: .infinity, alignment: isMultiline ? .topLeading : .leading)

                if showsClearButton && !text.isEmpty {
                    Button {
                        text = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Color.gray.opacity(0.8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear \(title)")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: minHeight, alignment: isMultiline ? .topLeading : .leading)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(
                        isFocused ? Color.black : Color.gray.opacity(0.7),
                        lineWidth: isFocused ? 1.5 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 4))
            .onTapGesture {
                isFocused = true
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var inputControl: some View {
        if isMultiline {
            if #available(iOS 16.0, *), !AppCompatibility.forceIOS15 {
                TextField(
                    "",
                    text: $text,
                    prompt: Text(placeholder).foregroundColor(Color.gray),
                    axis: .vertical
                )
                .font(AppFont.regular(14))
                .foregroundStyle(Color.black)
                .multilineTextAlignment(.leading)
                .focused($isFocused)
                .accessibilityLabel(accessibilityFieldLabel)
            } else {
                // iOS 15 fallback: TextField(axis: .vertical) requires iOS 16+.
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $text)
                        .font(AppFont.regular(14))
                        .foregroundStyle(Color.black)
                        .focused($isFocused)
                        .compatibleScrollContentBackground(.hidden)
                        .frame(height: max(minHeight - 24, 44))
                        .accessibilityLabel(accessibilityFieldLabel)

                    if text.isEmpty {
                        Text(placeholder)
                            .font(AppFont.regular(14))
                            .foregroundStyle(Color.gray)
                            .padding(.top, 8)
                            .padding(.leading, 5)
                            .allowsHitTesting(false)
                    }
                }
            }
        } else {
            TextField(
                "",
                text: $text,
                prompt: Text(placeholder).foregroundColor(Color.gray)
            )
            .font(AppFont.regular(14))
            .foregroundStyle(Color.black)
            .multilineTextAlignment(.leading)
            .focused($isFocused)
            .accessibilityLabel(accessibilityFieldLabel)
        }
    }
}

private struct TextInputFieldPreview: View {
    @State private var titleText = ""
    @State private var emptyPost = ""
    @State private var filledPost = "Can someone explain how to solve quadratic equations by completing the square?"

    var body: some View {
        VStack(spacing: 24) {
            TextInputField(
                title: "Title",
                text: $titleText,
                placeholder: "Enter title",
                isRequired: false,
                isMultiline: false
            )

            TextInputField(
                title: "Post",
                text: $emptyPost,
                placeholder: "Enter your post",
                isRequired: true
            )

            TextInputField(
                title: "Post",
                text: $filledPost,
                placeholder: "Enter your post",
                isRequired: true
            )
        }
        .padding(16)
        .background(Color.white)
    }
}

#Preview {
    TextInputFieldPreview()
}
