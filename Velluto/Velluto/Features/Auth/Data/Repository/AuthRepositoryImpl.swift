//
//  AuthRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Supabase

class AuthRepositoryImpl: AuthRepositoryProtocol {
    private let data: AuthDataSource
    init(data: AuthDataSource) { self.data = data }

    func emailValidation(email: String) async throws(AppError) {
        try await withAppError {
            try await self.data.emailValidation(email: email)
        }
    }

    func emailCodeValidation(email: String, code: String) async throws(AppError) -> Bool
    {
        let result = try await withAppError {
            try await self.data.emailCodeValidation(email: email, code: code)
        }
        
        return result.session?.accessToken != nil
    }

    func accountStatus() async throws(AppError) -> AccountStatus {
        return try await withAppError {
            try await self.data.accountStatus()
        }
    }
    
    func saveProfile(profile: UserProfileSetup) async throws(AppError) {
        // todo: i think withAppError not handle response as status code, and it's so imporatnt
        _ = try await withAppError {
            try await self.data.saveProfile(profile: profile)
        }
        
    }


    func isUsernameAvailable(username: String) async throws(AppError) -> Bool {
        return try await withAppError {
            try await self.data.isUsernameAvailable(username: username)
        }
    }

    func createPassword(password: String) async throws(AppError) {
        return try await withAppError {
            try await self.data.createPassword(password: password)
        }
    }


    func createAccount(user: User) async throws(AppError) {

    }

    func login(usernameOrEmail: String, password: String) async throws(AppError)
    {

    }

    func forgetPassword(email: String) async throws(AppError) {

    }

    func forgetPasswordCode(code: String) async throws(AppError) {

    }

    func newPassword(email: String, passowrd: String) async throws(AppError) {

    }
}
