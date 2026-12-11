//
//  AuthProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

protocol AuthRepositoryProtocol {
    func emailValidation(email: String)
    func emailCodeValidation(code: String)
    func usernameCheck(username: String)
    func createAccount(user: User)

    func login(usernameOrEmail: String, password: String)
    func forgetPassword(email: String)
    func forgetPasswordCode(code: String)
    func newPassword(email: String, passowrd: String)
}
