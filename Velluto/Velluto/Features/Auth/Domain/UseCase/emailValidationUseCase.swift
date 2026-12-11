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

    func callback(rawEmail: String) async throws(AppError) -> String {

        let email = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        
        guard email.isEmailValid() else { throw .invalidEmail }

        try await auth.emailValidation(email: rawEmail)

        return email
    }
}
