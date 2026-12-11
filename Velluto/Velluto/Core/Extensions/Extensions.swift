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
