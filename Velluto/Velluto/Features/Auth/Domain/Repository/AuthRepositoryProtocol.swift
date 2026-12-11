//
//  AuthProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

protocol AuthRepositoryProtocol: Sendable {
    func emailValidation(email: String) async throws(AppError)
    func emailCodeValidation(code: String) async throws(AppError)
    func usernameCheck(username: String) async throws(AppError)
    func createAccount(user: User) async throws(AppError)

    func login(usernameOrEmail: String, password: String) async throws(AppError)
    func forgetPassword(email: String) async throws(AppError)
    func forgetPasswordCode(code: String) async throws(AppError)
    func newPassword(email: String, passowrd: String) async throws(AppError)
}
