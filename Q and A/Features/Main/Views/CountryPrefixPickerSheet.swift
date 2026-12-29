//
//  CountryPrefixPickerSheet.swift
//  Q and A
//

import SwiftUI

struct CountryPrefixPickerSheet: View {

    let selectedPrefix: CountryPhonePrefix
    let onSelect: (CountryPhonePrefix) -> Void

    @State private var searchText = ""

    private var filteredCountries: [CountryPhonePrefix] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            return CountryPhonePrefix.all
        }

        let normalizedQuery = query.replacingOccurrences(of: "+", with: "")
        return CountryPhonePrefix.all.filter { country in
            country.name.localizedStandardContains(query)
                || country.dialCode.localizedStandardContains(query)
                || country.dialCode.replacingOccurrences(of: "+", with: "").contains(normalizedQuery)
                || country.id.localizedStandardContains(query)
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            DragIndicator()

            Text("Select Country Code")
                .font(AppFont.semi_bold(16))
                .foregroundColor(.black)
                .padding(.top, 12)

            TextField("Search country or code", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 20)
                .accessibilityLabel("Search country or code")

            ScrollView {
                LazyVStack(spacing: 0) {
                    if filteredCountries.isEmpty {
                        EmptyStateView(title: "No country found")
                            .padding(.top, 48)
                            .frame(maxWidth: .infinity)
                    } else {
                        ForEach(filteredCountries) { country in
                            Button {
                                onSelect(country)
                            } label: {
                                HStack(spacing: 12) {
                                    Text(country.flag)
                                        .font(.system(size: 22))

                                    Text(country.name)
                                        .font(AppFont.regular(15))
                                        .foregroundColor(.black)
                                        .multilineTextAlignment(.leading)

                                    Spacer(minLength: 8)

                                    Text(country.dialCode)
                                        .font(AppFont.medium(15))
                                        .foregroundColor(Color(hex: "#525B6C"))

                                    if country.id == selectedPrefix.id {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(Color(hex: "#00A3E0"))
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 14)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            Divider()
                                .padding(.leading, 20)
                        }
                    }
                }
            }
        }
        .background(Color.white)
    }
}

#Preview {
    CountryPrefixPickerSheet(selectedPrefix: .defaultPrefix) { _ in }
}
