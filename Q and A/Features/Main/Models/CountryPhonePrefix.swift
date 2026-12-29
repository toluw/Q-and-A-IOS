//
//  CountryPhonePrefix.swift
//  Q and A
//

import Foundation

struct CountryPhonePrefix: Identifiable, Hashable {
    let id: String
    let name: String
    let dialCode: String
    let flag: String

    static let nigeria = CountryPhonePrefix(id: "NG", name: "Nigeria", dialCode: "+234", flag: "🇳🇬")
    static let defaultPrefix: CountryPhonePrefix = nigeria

    /// Comprehensive list of country dial codes with Nigeria as default.
    /// Primary countries for shared dial codes (e.g. +1 US, +44 UK, +7 Russia) appear first
    /// so prefix extraction resolves ambiguously shared codes predictably.
    static let all: [CountryPhonePrefix] = [
        nigeria,
        CountryPhonePrefix(id: "GH", name: "Ghana", dialCode: "+233", flag: "🇬🇭"),
        CountryPhonePrefix(id: "KE", name: "Kenya", dialCode: "+254", flag: "🇰🇪"),
        CountryPhonePrefix(id: "ZA", name: "South Africa", dialCode: "+27", flag: "🇿🇦"),
        CountryPhonePrefix(id: "GB", name: "United Kingdom", dialCode: "+44", flag: "🇬🇧"),
        CountryPhonePrefix(id: "US", name: "United States", dialCode: "+1", flag: "🇺🇸"),
        CountryPhonePrefix(id: "CA", name: "Canada", dialCode: "+1", flag: "🇨🇦"),
        CountryPhonePrefix(id: "AF", name: "Afghanistan", dialCode: "+93", flag: "🇦🇫"),
        CountryPhonePrefix(id: "AL", name: "Albania", dialCode: "+355", flag: "🇦🇱"),
        CountryPhonePrefix(id: "DZ", name: "Algeria", dialCode: "+213", flag: "🇩🇿"),
        CountryPhonePrefix(id: "AO", name: "Angola", dialCode: "+244", flag: "🇦🇴"),
        CountryPhonePrefix(id: "AR", name: "Argentina", dialCode: "+54", flag: "🇦🇷"),
        CountryPhonePrefix(id: "AM", name: "Armenia", dialCode: "+374", flag: "🇦🇲"),
        CountryPhonePrefix(id: "AU", name: "Australia", dialCode: "+61", flag: "🇦🇺"),
        CountryPhonePrefix(id: "AT", name: "Austria", dialCode: "+43", flag: "🇦🇹"),
        CountryPhonePrefix(id: "AZ", name: "Azerbaijan", dialCode: "+994", flag: "🇦🇿"),
        CountryPhonePrefix(id: "BS", name: "Bahamas", dialCode: "+1242", flag: "🇧🇸"),
        CountryPhonePrefix(id: "BH", name: "Bahrain", dialCode: "+973", flag: "🇧🇭"),
        CountryPhonePrefix(id: "BD", name: "Bangladesh", dialCode: "+880", flag: "🇧🇩"),
        CountryPhonePrefix(id: "BB", name: "Barbados", dialCode: "+1246", flag: "🇧🇧"),
        CountryPhonePrefix(id: "BY", name: "Belarus", dialCode: "+375", flag: "🇧🇾"),
        CountryPhonePrefix(id: "BE", name: "Belgium", dialCode: "+32", flag: "🇧🇪"),
        CountryPhonePrefix(id: "BZ", name: "Belize", dialCode: "+501", flag: "🇧🇿"),
        CountryPhonePrefix(id: "BJ", name: "Benin", dialCode: "+229", flag: "🇧🇯"),
        CountryPhonePrefix(id: "BT", name: "Bhutan", dialCode: "+975", flag: "🇧🇹"),
        CountryPhonePrefix(id: "BO", name: "Bolivia", dialCode: "+591", flag: "🇧🇴"),
        CountryPhonePrefix(id: "BA", name: "Bosnia and Herzegovina", dialCode: "+387", flag: "🇧🇦"),
        CountryPhonePrefix(id: "BW", name: "Botswana", dialCode: "+267", flag: "🇧🇼"),
        CountryPhonePrefix(id: "BR", name: "Brazil", dialCode: "+55", flag: "🇧🇷"),
        CountryPhonePrefix(id: "BN", name: "Brunei", dialCode: "+673", flag: "🇧🇳"),
        CountryPhonePrefix(id: "BG", name: "Bulgaria", dialCode: "+359", flag: "🇧🇬"),
        CountryPhonePrefix(id: "BF", name: "Burkina Faso", dialCode: "+226", flag: "🇧🇫"),
        CountryPhonePrefix(id: "BI", name: "Burundi", dialCode: "+257", flag: "🇧🇮"),
        CountryPhonePrefix(id: "KH", name: "Cambodia", dialCode: "+855", flag: "🇰🇭"),
        CountryPhonePrefix(id: "CM", name: "Cameroon", dialCode: "+237", flag: "🇨🇲"),
        CountryPhonePrefix(id: "CV", name: "Cape Verde", dialCode: "+238", flag: "🇨🇻"),
        CountryPhonePrefix(id: "CF", name: "Central African Republic", dialCode: "+236", flag: "🇨🇫"),
        CountryPhonePrefix(id: "TD", name: "Chad", dialCode: "+235", flag: "🇹🇩"),
        CountryPhonePrefix(id: "CL", name: "Chile", dialCode: "+56", flag: "🇨🇱"),
        CountryPhonePrefix(id: "CN", name: "China", dialCode: "+86", flag: "🇨🇳"),
        CountryPhonePrefix(id: "CO", name: "Colombia", dialCode: "+57", flag: "🇨🇴"),
        CountryPhonePrefix(id: "KM", name: "Comoros", dialCode: "+269", flag: "🇰🇲"),
        CountryPhonePrefix(id: "CG", name: "Congo", dialCode: "+242", flag: "🇨🇬"),
        CountryPhonePrefix(id: "CD", name: "Congo (DRC)", dialCode: "+243", flag: "🇨🇩"),
        CountryPhonePrefix(id: "CR", name: "Costa Rica", dialCode: "+506", flag: "🇨🇷"),
        CountryPhonePrefix(id: "CI", name: "Côte d'Ivoire", dialCode: "+225", flag: "🇨🇮"),
        CountryPhonePrefix(id: "HR", name: "Croatia", dialCode: "+385", flag: "🇭🇷"),
        CountryPhonePrefix(id: "CU", name: "Cuba", dialCode: "+53", flag: "🇨🇺"),
        CountryPhonePrefix(id: "CY", name: "Cyprus", dialCode: "+357", flag: "🇨🇾"),
        CountryPhonePrefix(id: "CZ", name: "Czech Republic", dialCode: "+420", flag: "🇨🇿"),
        CountryPhonePrefix(id: "DK", name: "Denmark", dialCode: "+45", flag: "🇩🇰"),
        CountryPhonePrefix(id: "DJ", name: "Djibouti", dialCode: "+253", flag: "🇩🇯"),
        CountryPhonePrefix(id: "DO", name: "Dominican Republic", dialCode: "+1809", flag: "🇩🇴"),
        CountryPhonePrefix(id: "EC", name: "Ecuador", dialCode: "+593", flag: "🇪🇨"),
        CountryPhonePrefix(id: "EG", name: "Egypt", dialCode: "+20", flag: "🇪🇬"),
        CountryPhonePrefix(id: "SV", name: "El Salvador", dialCode: "+503", flag: "🇸🇻"),
        CountryPhonePrefix(id: "GQ", name: "Equatorial Guinea", dialCode: "+240", flag: "🇬🇶"),
        CountryPhonePrefix(id: "ER", name: "Eritrea", dialCode: "+291", flag: "🇪🇷"),
        CountryPhonePrefix(id: "EE", name: "Estonia", dialCode: "+372", flag: "🇪🇪"),
        CountryPhonePrefix(id: "SZ", name: "Eswatini", dialCode: "+268", flag: "🇸🇿"),
        CountryPhonePrefix(id: "ET", name: "Ethiopia", dialCode: "+251", flag: "🇪🇹"),
        CountryPhonePrefix(id: "FJ", name: "Fiji", dialCode: "+679", flag: "🇫🇯"),
        CountryPhonePrefix(id: "FI", name: "Finland", dialCode: "+358", flag: "🇫🇮"),
        CountryPhonePrefix(id: "FR", name: "France", dialCode: "+33", flag: "🇫🇷"),
        CountryPhonePrefix(id: "GA", name: "Gabon", dialCode: "+241", flag: "🇬🇦"),
        CountryPhonePrefix(id: "GM", name: "Gambia", dialCode: "+220", flag: "🇬🇲"),
        CountryPhonePrefix(id: "GE", name: "Georgia", dialCode: "+995", flag: "🇬🇪"),
        CountryPhonePrefix(id: "DE", name: "Germany", dialCode: "+49", flag: "🇩🇪"),
        CountryPhonePrefix(id: "GR", name: "Greece", dialCode: "+30", flag: "🇬🇷"),
        CountryPhonePrefix(id: "GT", name: "Guatemala", dialCode: "+502", flag: "🇬🇹"),
        CountryPhonePrefix(id: "GN", name: "Guinea", dialCode: "+224", flag: "🇬🇳"),
        CountryPhonePrefix(id: "GW", name: "Guinea-Bissau", dialCode: "+245", flag: "🇬🇼"),
        CountryPhonePrefix(id: "GY", name: "Guyana", dialCode: "+592", flag: "🇬🇾"),
        CountryPhonePrefix(id: "HT", name: "Haiti", dialCode: "+509", flag: "🇭🇹"),
        CountryPhonePrefix(id: "HN", name: "Honduras", dialCode: "+504", flag: "🇭🇳"),
        CountryPhonePrefix(id: "HK", name: "Hong Kong", dialCode: "+852", flag: "🇭🇰"),
        CountryPhonePrefix(id: "HU", name: "Hungary", dialCode: "+36", flag: "🇭🇺"),
        CountryPhonePrefix(id: "IS", name: "Iceland", dialCode: "+354", flag: "🇮🇸"),
        CountryPhonePrefix(id: "IN", name: "India", dialCode: "+91", flag: "🇮🇳"),
        CountryPhonePrefix(id: "ID", name: "Indonesia", dialCode: "+62", flag: "🇮🇩"),
        CountryPhonePrefix(id: "IR", name: "Iran", dialCode: "+98", flag: "🇮🇷"),
        CountryPhonePrefix(id: "IQ", name: "Iraq", dialCode: "+964", flag: "🇮🇶"),
        CountryPhonePrefix(id: "IE", name: "Ireland", dialCode: "+353", flag: "🇮🇪"),
        CountryPhonePrefix(id: "IL", name: "Israel", dialCode: "+972", flag: "🇮🇱"),
        CountryPhonePrefix(id: "IT", name: "Italy", dialCode: "+39", flag: "🇮🇹"),
        CountryPhonePrefix(id: "JM", name: "Jamaica", dialCode: "+1876", flag: "🇯🇲"),
        CountryPhonePrefix(id: "JP", name: "Japan", dialCode: "+81", flag: "🇯🇵"),
        CountryPhonePrefix(id: "JO", name: "Jordan", dialCode: "+962", flag: "🇯🇴"),
        CountryPhonePrefix(id: "KZ", name: "Kazakhstan", dialCode: "+7", flag: "🇰🇿"),
        CountryPhonePrefix(id: "KW", name: "Kuwait", dialCode: "+965", flag: "🇰🇼"),
        CountryPhonePrefix(id: "KG", name: "Kyrgyzstan", dialCode: "+996", flag: "🇰🇬"),
        CountryPhonePrefix(id: "LA", name: "Laos", dialCode: "+856", flag: "🇱🇦"),
        CountryPhonePrefix(id: "LV", name: "Latvia", dialCode: "+371", flag: "🇱🇻"),
        CountryPhonePrefix(id: "LB", name: "Lebanon", dialCode: "+961", flag: "🇱🇧"),
        CountryPhonePrefix(id: "LS", name: "Lesotho", dialCode: "+266", flag: "🇱🇸"),
        CountryPhonePrefix(id: "LR", name: "Liberia", dialCode: "+231", flag: "🇱🇷"),
        CountryPhonePrefix(id: "LY", name: "Libya", dialCode: "+218", flag: "🇱🇾"),
        CountryPhonePrefix(id: "LT", name: "Lithuania", dialCode: "+370", flag: "🇱🇹"),
        CountryPhonePrefix(id: "LU", name: "Luxembourg", dialCode: "+352", flag: "🇱🇺"),
        CountryPhonePrefix(id: "MO", name: "Macau", dialCode: "+853", flag: "🇲🇴"),
        CountryPhonePrefix(id: "MG", name: "Madagascar", dialCode: "+261", flag: "🇲🇬"),
        CountryPhonePrefix(id: "MW", name: "Malawi", dialCode: "+265", flag: "🇲🇼"),
        CountryPhonePrefix(id: "MY", name: "Malaysia", dialCode: "+60", flag: "🇲🇾"),
        CountryPhonePrefix(id: "MV", name: "Maldives", dialCode: "+960", flag: "🇲🇻"),
        CountryPhonePrefix(id: "ML", name: "Mali", dialCode: "+223", flag: "🇲🇱"),
        CountryPhonePrefix(id: "MT", name: "Malta", dialCode: "+356", flag: "🇲🇹"),
        CountryPhonePrefix(id: "MR", name: "Mauritania", dialCode: "+222", flag: "🇲🇷"),
        CountryPhonePrefix(id: "MU", name: "Mauritius", dialCode: "+230", flag: "🇲🇺"),
        CountryPhonePrefix(id: "MX", name: "Mexico", dialCode: "+52", flag: "🇲🇽"),
        CountryPhonePrefix(id: "MD", name: "Moldova", dialCode: "+373", flag: "🇲🇩"),
        CountryPhonePrefix(id: "MC", name: "Monaco", dialCode: "+377", flag: "🇲🇨"),
        CountryPhonePrefix(id: "MN", name: "Mongolia", dialCode: "+976", flag: "🇲🇳"),
        CountryPhonePrefix(id: "ME", name: "Montenegro", dialCode: "+382", flag: "🇲🇪"),
        CountryPhonePrefix(id: "MA", name: "Morocco", dialCode: "+212", flag: "🇲🇦"),
        CountryPhonePrefix(id: "MZ", name: "Mozambique", dialCode: "+258", flag: "🇲🇿"),
        CountryPhonePrefix(id: "MM", name: "Myanmar", dialCode: "+95", flag: "🇲🇲"),
        CountryPhonePrefix(id: "NA", name: "Namibia", dialCode: "+264", flag: "🇳🇦"),
        CountryPhonePrefix(id: "NP", name: "Nepal", dialCode: "+977", flag: "🇳🇵"),
        CountryPhonePrefix(id: "NL", name: "Netherlands", dialCode: "+31", flag: "🇳🇱"),
        CountryPhonePrefix(id: "NZ", name: "New Zealand", dialCode: "+64", flag: "🇳🇿"),
        CountryPhonePrefix(id: "NI", name: "Nicaragua", dialCode: "+505", flag: "🇳🇮"),
        CountryPhonePrefix(id: "NE", name: "Niger", dialCode: "+227", flag: "🇳🇪"),
        CountryPhonePrefix(id: "MK", name: "North Macedonia", dialCode: "+389", flag: "🇲🇰"),
        CountryPhonePrefix(id: "NO", name: "Norway", dialCode: "+47", flag: "🇳🇴"),
        CountryPhonePrefix(id: "OM", name: "Oman", dialCode: "+968", flag: "🇴🇲"),
        CountryPhonePrefix(id: "PK", name: "Pakistan", dialCode: "+92", flag: "🇵🇰"),
        CountryPhonePrefix(id: "PS", name: "Palestine", dialCode: "+970", flag: "🇵🇸"),
        CountryPhonePrefix(id: "PA", name: "Panama", dialCode: "+507", flag: "🇵🇦"),
        CountryPhonePrefix(id: "PG", name: "Papua New Guinea", dialCode: "+675", flag: "🇵🇬"),
        CountryPhonePrefix(id: "PY", name: "Paraguay", dialCode: "+595", flag: "🇵🇾"),
        CountryPhonePrefix(id: "PE", name: "Peru", dialCode: "+51", flag: "🇵🇪"),
        CountryPhonePrefix(id: "PH", name: "Philippines", dialCode: "+63", flag: "🇵🇭"),
        CountryPhonePrefix(id: "PL", name: "Poland", dialCode: "+48", flag: "🇵🇱"),
        CountryPhonePrefix(id: "PT", name: "Portugal", dialCode: "+351", flag: "🇵🇹"),
        CountryPhonePrefix(id: "QA", name: "Qatar", dialCode: "+974", flag: "🇶🇦"),
        CountryPhonePrefix(id: "RO", name: "Romania", dialCode: "+40", flag: "🇷🇴"),
        CountryPhonePrefix(id: "RU", name: "Russia", dialCode: "+7", flag: "🇷🇺"),
        CountryPhonePrefix(id: "RW", name: "Rwanda", dialCode: "+250", flag: "🇷🇼"),
        CountryPhonePrefix(id: "SA", name: "Saudi Arabia", dialCode: "+966", flag: "🇸🇦"),
        CountryPhonePrefix(id: "SN", name: "Senegal", dialCode: "+221", flag: "🇸🇳"),
        CountryPhonePrefix(id: "RS", name: "Serbia", dialCode: "+381", flag: "🇷🇸"),
        CountryPhonePrefix(id: "SC", name: "Seychelles", dialCode: "+248", flag: "🇸🇨"),
        CountryPhonePrefix(id: "SL", name: "Sierra Leone", dialCode: "+232", flag: "🇸🇱"),
        CountryPhonePrefix(id: "SG", name: "Singapore", dialCode: "+65", flag: "🇸🇬"),
        CountryPhonePrefix(id: "SK", name: "Slovakia", dialCode: "+421", flag: "🇸🇰"),
        CountryPhonePrefix(id: "SI", name: "Slovenia", dialCode: "+386", flag: "🇸🇮"),
        CountryPhonePrefix(id: "SO", name: "Somalia", dialCode: "+252", flag: "🇸🇴"),
        CountryPhonePrefix(id: "KR", name: "South Korea", dialCode: "+82", flag: "🇰🇷"),
        CountryPhonePrefix(id: "SS", name: "South Sudan", dialCode: "+211", flag: "🇸🇸"),
        CountryPhonePrefix(id: "ES", name: "Spain", dialCode: "+34", flag: "🇪🇸"),
        CountryPhonePrefix(id: "LK", name: "Sri Lanka", dialCode: "+94", flag: "🇱🇰"),
        CountryPhonePrefix(id: "SD", name: "Sudan", dialCode: "+249", flag: "🇸🇩"),
        CountryPhonePrefix(id: "SE", name: "Sweden", dialCode: "+46", flag: "🇸🇪"),
        CountryPhonePrefix(id: "CH", name: "Switzerland", dialCode: "+41", flag: "🇨🇭"),
        CountryPhonePrefix(id: "SY", name: "Syria", dialCode: "+963", flag: "🇸🇾"),
        CountryPhonePrefix(id: "TW", name: "Taiwan", dialCode: "+886", flag: "🇹🇼"),
        CountryPhonePrefix(id: "TJ", name: "Tajikistan", dialCode: "+992", flag: "🇹🇯"),
        CountryPhonePrefix(id: "TZ", name: "Tanzania", dialCode: "+255", flag: "🇹🇿"),
        CountryPhonePrefix(id: "TH", name: "Thailand", dialCode: "+66", flag: "🇹🇭"),
        CountryPhonePrefix(id: "TG", name: "Togo", dialCode: "+228", flag: "🇹🇬"),
        CountryPhonePrefix(id: "TT", name: "Trinidad and Tobago", dialCode: "+1868", flag: "🇹🇹"),
        CountryPhonePrefix(id: "TN", name: "Tunisia", dialCode: "+216", flag: "🇹🇳"),
        CountryPhonePrefix(id: "TR", name: "Turkey", dialCode: "+90", flag: "🇹🇷"),
        CountryPhonePrefix(id: "TM", name: "Turkmenistan", dialCode: "+993", flag: "🇹🇲"),
        CountryPhonePrefix(id: "UG", name: "Uganda", dialCode: "+256", flag: "🇺🇬"),
        CountryPhonePrefix(id: "UA", name: "Ukraine", dialCode: "+380", flag: "🇺🇦"),
        CountryPhonePrefix(id: "AE", name: "United Arab Emirates", dialCode: "+971", flag: "🇦🇪"),
        CountryPhonePrefix(id: "UY", name: "Uruguay", dialCode: "+598", flag: "🇺🇾"),
        CountryPhonePrefix(id: "UZ", name: "Uzbekistan", dialCode: "+998", flag: "🇺🇿"),
        CountryPhonePrefix(id: "VE", name: "Venezuela", dialCode: "+58", flag: "🇻🇪"),
        CountryPhonePrefix(id: "VN", name: "Vietnam", dialCode: "+84", flag: "🇻🇳"),
        CountryPhonePrefix(id: "YE", name: "Yemen", dialCode: "+967", flag: "🇾🇪"),
        CountryPhonePrefix(id: "ZM", name: "Zambia", dialCode: "+260", flag: "🇿🇲"),
        CountryPhonePrefix(id: "ZW", name: "Zimbabwe", dialCode: "+263", flag: "🇿🇼")
    ]

    /// Sorted by descending dial-code length so longer prefixes (e.g. +234, +1876) match before shorter ones (+2, +1).
    private static let matchOrdered: [CountryPhonePrefix] = {
        all.enumerated()
            .sorted { lhs, rhs in
                if lhs.element.dialCode.count != rhs.element.dialCode.count {
                    return lhs.element.dialCode.count > rhs.element.dialCode.count
                }
                return lhs.offset < rhs.offset
            }
            .map(\.element)
    }()

    /// Extracts an international dial-code prefix from `rawPhone` if present.
    /// Defaults to Nigerian (+234) when no prefix is found.
    static func extract(from rawPhone: String) -> (prefix: CountryPhonePrefix, nationalNumber: String) {
        let trimmed = rawPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return (defaultPrefix, "")
        }

        // Keep only leading '+' and digits for prefix detection.
        var normalized = ""
        for (index, character) in trimmed.enumerated() {
            if character == "+" && index == 0 {
                normalized.append(character)
            } else if character.isNumber {
                normalized.append(character)
            }
        }

        // Convert international exit prefix "00" (e.g. 00234...) into "+".
        if normalized.hasPrefix("00") && normalized.count > 4 {
            normalized = "+" + String(normalized.dropFirst(2))
        }

        if normalized.hasPrefix("+") {
            for country in matchOrdered where normalized.hasPrefix(country.dialCode) {
                let remainder = String(normalized.dropFirst(country.dialCode.count))
                return (country, remainder)
            }
            // Fallback: strip unmatched '+' and keep digits with default prefix.
            let digitsOnly = String(normalized.dropFirst())
            return (defaultPrefix, digitsOnly)
        }

        // Handle unprefixed Nigerian numbers saved with leading 234 (e.g. 2348055578829).
        if normalized.hasPrefix("234") && normalized.count >= 12 {
            let remainder = String(normalized.dropFirst(3))
            return (.nigeria, remainder)
        }

        return (defaultPrefix, normalized)
    }

    /// Combines this country prefix with a user-entered local phone number into E.164 format.
    func formatE164(localNumber: String) -> String {
        let trimmed = localNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        // If the user pasted an international number starting with '+', extract cleanly.
        if trimmed.hasPrefix("+") || trimmed.hasPrefix("00") {
            let extracted = CountryPhonePrefix.extract(from: trimmed)
            return extracted.prefix.formatE164(localNumber: extracted.nationalNumber)
        }

        let digits = trimmed.filter(\.isNumber)
        let nationalDigits = String(digits.drop(while: { $0 == "0" }))
        guard !nationalDigits.isEmpty else { return "" }

        return "\(dialCode)\(nationalDigits)"
    }

    /// Validates that combining this prefix with `localNumber` yields a valid E.164 phone number.
    func isValidE164(localNumber: String) -> Bool {
        let e164 = formatE164(localNumber: localNumber)
        guard e164.hasPrefix("+") else { return false }

        let totalDigits = e164.dropFirst().filter(\.isNumber)
        let dialDigitsCount = dialCode.dropFirst().filter(\.isNumber).count
        let nationalDigitsCount = totalDigits.count - dialDigitsCount

        // ITU-T E.164 allows up to 15 digits total; require at least 6 local subscriber digits.
        return nationalDigitsCount >= 6 && totalDigits.count >= 7 && totalDigits.count <= 15
    }
}
