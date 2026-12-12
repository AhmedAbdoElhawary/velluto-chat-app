//
//  AuthProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//


protocol AuthRepositoryProtocol: Sendable {
    func emailValidation(email: String) async throws(AppError)
    func emailCodeValidation(email: String, code: String) async throws(AppError) -> Bool
    func saveProfile(profile: UserProfileSetup) async throws(AppError)
    func isUsernameAvailable(username: String) async throws(AppError) -> Bool
    func createPassword(password: String) async throws(AppError)
    func accountStatus() async throws(AppError) -> AccountStatus
    func createAccount(user: User) async throws(AppError)

    func login(usernameOrEmail: String, password: String) async throws(AppError)
    func forgetPassword(email: String) async throws(AppError)
    func forgetPasswordCode(code: String) async throws(AppError)
    func newPassword(email: String, passowrd: String) async throws(AppError)
}
