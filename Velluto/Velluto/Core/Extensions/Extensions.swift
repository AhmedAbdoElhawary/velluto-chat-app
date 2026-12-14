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
    var isUsernameValid: Bool { lowercasedNormalized == self && count >= 3 }

    private var lowercasedNormalized: String {
        let allowed = lowercased().filter {
            ("a"..."z").contains($0) || ("0"..."9").contains($0) || $0 == "_"
        }
        return String(allowed.prefix(20))
    }
}
extension String {

    // TODO(ahmed): set Auth > Providers > Email > minimum password length to 8 in the dashboard, the server allows 6 by default
    /// supabase rejects a password over 72 bytes
    var isPasswordValid: Bool { count >= 8 && utf8.count <= 72 }
}
