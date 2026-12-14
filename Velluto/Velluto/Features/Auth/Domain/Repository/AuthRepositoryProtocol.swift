//
//  AuthProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//


protocol AuthRepositoryProtocol: Sendable {
    func emailValidation(email: String) async throws(AppError)
    func emailCodeValidation(email: String, code: String) async throws(AppError)
    func emailHasAccount(email: String) async throws(AppError) -> Bool
    func saveProfile(profile: UserProfileSetup) async throws(AppError)
    func isUsernameAvailable(username: String) async throws(AppError) -> Bool
    func createPassword(password: String) async throws(AppError)
    func accountStatus() async throws(AppError) -> AccountStatus

    func signIn(email: String, password: String) async throws(AppError)
    func signIn(username: String, password: String) async throws(AppError)
    func loginNeedsPassword(login: String) async throws(AppError) -> Bool
    func resetPassword(email: String) async throws(AppError)
    func resetCodeValidation(email: String, code: String) async throws(AppError)
    func signOut() async
    func isFirstTime()
    func deleteAccount() async throws(AppError)
    func signedOutEvents() -> AsyncStream<Void>
}
