//
//  EmailCodeValidationUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//

import Foundation

struct EmailCodeValidationUseCase {
    let auth: AuthRepositoryProtocol

    private func validate(code: String) throws(AppError) -> String {
        let code = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard code.count == 6, code.allSatisfy(\.isNumber) else { throw .invalidCode }
        return code
    }

    func callback(email: String, code: String) async throws(AppError) -> AccountStatus {
        let code = try validate(code: code)
        try await auth.emailCodeValidation(email: email, code: code)
        return try await auth.accountStatus()
    }
}
