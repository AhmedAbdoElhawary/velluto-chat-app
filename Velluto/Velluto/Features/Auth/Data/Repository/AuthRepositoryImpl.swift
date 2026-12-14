//
//  AuthRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation
import Supabase

class AuthRepositoryImpl: AuthRepositoryProtocol {
    private let data: AuthDataSource
    init(data: AuthDataSource) { self.data = data }

    private static let readyAccountKey = "readyAccountId"
    private static let firstTimeOnBoardingKey = "firstTimeOnBoardingId"

    func emailValidation(email: String) async throws(AppError) {
        try await withAppError {
            try await self.data.emailValidation(email: email)
        }
    }

    func emailCodeValidation(email: String, code: String) async throws(AppError) {
        try await withAppError {
            try await self.data.emailCodeValidation(email: email, code: code)
        }
    }

    func emailHasAccount(email: String) async throws(AppError) -> Bool {
        try await withAppError {
            try await self.data.emailHasAccount(email: email)
        }
    }

    func accountStatus() async throws(AppError) -> AccountStatus {
        if isFirstTimeFunc() { return .initailOnBoarding }
        
        guard let id = data.currentUserId else { return .signedOut }
        if id == UserDefaults.standard.string(forKey: Self.readyAccountKey) { return .ready }

        let status = try await withAppError { try await self.data.accountStatus() }
        
        if status == .ready {
            UserDefaults.standard.set(id, forKey: Self.readyAccountKey)
        }
        
        return status
    }
    
    private func isFirstTimeFunc() -> Bool {
        return !UserDefaults.standard.bool(forKey: Self.firstTimeOnBoardingKey)
    }
    
    func isFirstTime() {
        if !isFirstTimeFunc() { return }
        UserDefaults.standard.set(true, forKey: Self.firstTimeOnBoardingKey)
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

    func signIn(email: String, password: String) async throws(AppError) {
        try await withAppError {
            try await self.data.signIn(email: email, password: password)
        }
    }

    func signIn(username: String, password: String) async throws(AppError) {
        try await withAppError {
            try await self.data.signIn(username: username, password: password)
        }
    }

    func loginNeedsPassword(login: String) async throws(AppError) -> Bool {
        try await withAppError {
            try await self.data.loginNeedsPassword(login: login)
        }
    }

    func resetPassword(email: String) async throws(AppError) {
        try await withAppError {
            try await self.data.resetPassword(email: email)
        }
    }

    func resetCodeValidation(email: String, code: String) async throws(AppError) {
        try await withAppError {
            try await self.data.resetCodeValidation(email: email, code: code)
        }
    }

    func signOut() async {
        UserDefaults.standard.removeObject(forKey: Self.readyAccountKey)
        await data.signOut()
    }

    func deleteAccount() async throws(AppError) {
        try await withAppError {
            try await self.data.deleteAccount()
        }
        UserDefaults.standard.removeObject(forKey: Self.readyAccountKey)
    }

    func signedOutEvents() -> AsyncStream<Void> {
        data.signedOutEvents()
    }
}
