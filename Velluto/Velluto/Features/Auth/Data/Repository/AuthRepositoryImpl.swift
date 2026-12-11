//
//  AuthRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

class AuthRepositoryImpl: AuthRepositoryProtocol{
    func emailValidation(email: String) async throws(AppError) {
        <#code#>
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
    
    func login(usernameOrEmail: String, password: String) async throws(AppError) {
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
