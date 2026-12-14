//
//  SignInUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//

import Foundation

struct SignInUseCase {
    let auth: AuthRepositoryProtocol

    func callback(login: String, password: String) async throws(AppError) -> AccountStatus {
        let login = login.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        do {
            if login.isEmailValid() {
                try await auth.signIn(email: login, password: password)
            } else {
                try await auth.signIn(username: String(login.trimmingPrefix("@")), password: password)
            }
        } catch .invalidCredentials {
            /// an unfinished account made with an email code has no password to match
            if (try? await auth.loginNeedsPassword(login: login)) == true { throw .noPassword }
            throw .invalidCredentials
        }
        // normal error will be throw for the previous
        
        // if user alredy signin successfuly, means he is ready
        return .ready
    }
}
