//
//  AuthProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

protocol AuthRepositoryProtocol {
    func emailValidation(email: String) async throws
    func emailCodeValidation(code: String) async throws
    func usernameCheck(username: String) async throws
    func createAccount(user: User) async throws

    func login(usernameOrEmail: String, password: String) async throws
    func forgetPassword(email: String) async throws
    func forgetPasswordCode(code: String) async throws
    func newPassword(email: String, passowrd: String) async throws
}
