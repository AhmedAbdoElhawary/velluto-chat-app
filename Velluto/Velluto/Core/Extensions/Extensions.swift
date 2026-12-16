//
//  Extensions.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation

extension String {
    func isEmailValid() -> Bool {
        wholeMatch(of: /[^@\s]+@[^@\s]+\.[^@\s]+/) != nil
    }
}

extension String {
    var isUsernameValid: Bool {
        usernameLowercasedNormalized == self && count >= 3
    }

    var usernameLowercasedNormalized: String {
        let allowed = lowercased().filter {
            ("a"..."z").contains($0) || ("0"..."9").contains($0) || $0 == "_"
        }
        return String(allowed.prefix(20))
    }
}

extension String {
    var isPasswordValid: Bool { count >= 8 }
}

extension String {
    var nameShortCut: String {
        String(split(separator: " ").prefix(2).compactMap(\.first)).uppercased()
    }

    var firstName: String { String(prefix { $0 != " " }) }

    var isBlank: Bool { allSatisfy(\.isWhitespace) }
}

extension Date {
    var formattedDate: LocalizedStringResource {
        if Calendar.current.isDateInToday(self) {
            return LocalizedStringResource(
                stringLiteral: formatted(date: .omitted, time: .shortened)
            )
        }

        if Calendar.current.isDateInYesterday(self) {
            return Strings.yesterday
        }

        if Calendar.current.isDate(
            self,
            equalTo: .now,
            toGranularity: .weekOfYear
        ) {
            return LocalizedStringResource(
                stringLiteral: formatted(.dateTime.weekday(.abbreviated))
            )

        }

        return LocalizedStringResource(
            stringLiteral: formatted(date: .numeric, time: .omitted)
        )

    }
}
