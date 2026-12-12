//
//  SelectionInputField.swift
//  Q and A
//
//  Created by GIGL-PC on 12/12/2026.
//

import SwiftUI

struct SelectionInputField: View {
    let title: String
    let value: String?
    let placeholder: String
    let isRequired: Bool
    let action: () -> Void

    init(
        title: String,
        value: String? = nil,
        placeholder: String = "Select",
        isRequired: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.value = value
        self.placeholder = placeholder
        self.isRequired = isRequired
        self.action = action
    }

    private var selectedText: String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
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

            Button(action: action) {
                HStack(spacing: 10) {
                    Text(selectedText ?? placeholder)
                        .font(AppFont.regular(14))
                        .foregroundStyle(selectedText == nil ? Color.gray : Color.black)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.gray)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.gray.opacity(0.7), lineWidth: 1)
                )
                .contentShape(RoundedRectangle(cornerRadius: 4))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isRequired ? "\(title), required" : title)
            .accessibilityValue(selectedText ?? placeholder)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    VStack(spacing: 20) {
        SelectionInputField(
            title: "Category",
            value: nil,
            isRequired: true,
            action: {}
        )

        SelectionInputField(
            title: "Sub-Category",
            value: "Mathematics",
            isRequired: false,
            action: {}
        )
    }
    .padding(16)
    .background(Color.white)
}
