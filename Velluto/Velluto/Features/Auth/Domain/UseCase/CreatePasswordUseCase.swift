//
//  CreatePasswordUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//

import Foundation

struct CreatePasswordUseCase {
    let auth: AuthRepositoryProtocol

     func validate(password: String) throws(AppError) -> Bool {
         if password.isPasswordValid { true } else { throw .weakPassword }
    }

    func callback(password: String) async throws(AppError) {
        guard try validate(password: password) else {
            throw .custom(error: Strings.errorWeakPassword)
        }
        try await auth.createPassword(password: password)
    }
}
