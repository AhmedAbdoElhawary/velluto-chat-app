//
//  Extensions.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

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
