//
//  USernameAvailableUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//

import Foundation

struct UsernameAvailableUseCase {
    let auth: AuthRepositoryProtocol

    func callback(username: String) async throws(AppError) -> Bool {
        guard username.isUsernameValid else {
            throw .custom(error: Strings.usernameInvalid)
        }
        let isValid = try await auth.isUsernameAvailable(username: username)

        guard isValid else { throw .custom(error: Strings.usernameExist) }

        return true
    }
}
