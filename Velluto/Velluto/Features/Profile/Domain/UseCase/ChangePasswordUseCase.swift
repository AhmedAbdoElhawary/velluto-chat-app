//
//  ChangePasswordUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

struct ChangePasswordUseCase {
    let profile: ProfileRepositoryProtocol

    func callback(current: String, new: String) async throws(AppError) {
        guard new.isPasswordValid else { throw .weakPassword }
        do {
            try await profile.checkPassword(current)
        } catch .invalidCredentials {
            throw .custom(error: Strings.passwordWrong)
        }
        try await profile.changePassword(to: new)
    }
}
