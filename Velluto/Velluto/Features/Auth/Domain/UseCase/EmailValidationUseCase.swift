//
//  emailValidationUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation

enum EmailError: Error { case empty, invalidFormat }
struct EmailValidationUseCase {
    let auth: AuthRepositoryProtocol

    func validate(rawEmail: String) throws(AppError) -> String {
        let email = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard email.isEmailValid() else { throw .invalidEmail }
        return email
    }
    
    func callback(rawEmail: String) async throws(AppError) -> String {
        let email = try validate(rawEmail: rawEmail)
        if try await auth.emailHasAccount(email: email) {
            throw .custom(error: Strings.errorEmailHasAccount)
        }
        try await auth.emailValidation(email: email)
        return email
    }
}
