//
//  AuthRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Supabase

class AuthRepositoryImpl: AuthRepositoryProtocol {
    private let client: SupabaseClient
    init(client: SupabaseClient) { self.client = client }

    func emailValidation(email: String) async throws(AppError) {
        try await withAppError {
            // why shouldCreateUser == false ? because in some edge cases user can close the app after setting OTP
            try await self.client.auth.signInWithOTP(
                email: email,
                shouldCreateUser: false
            )
        }
    }

    func emailCodeValidation(code: String) async throws(AppError) {
        <#code#>
    }

    func usernameCheck(username: String) async throws(AppError) {
        <#code#>
    }

    func createAccount(user: User) async throws(AppError) {
        <#code#>
    }

    func login(usernameOrEmail: String, password: String) async throws(AppError)
    {
        <#code#>
    }

    func forgetPassword(email: String) async throws(AppError) {
        <#code#>
    }

    func forgetPasswordCode(code: String) async throws(AppError) {
        <#code#>
    }

    func newPassword(email: String, passowrd: String) async throws(AppError) {
        <#code#>
    }

}
