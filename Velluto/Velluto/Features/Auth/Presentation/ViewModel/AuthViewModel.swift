//
//  AuthState.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

final class AuthViewModel {
    let auth: AuthRepositoryProtocol
    init(auth: AuthRepositoryProtocol) { self.auth = auth }

    // ----------------------
    lazy var emailValidationState: AuthState<String, String> = AuthState.initial
    // ----------------------
    func validateEmail(email: String) async {
        emailValidationState = AuthState.loading
        
        do {
            let valid = try await auth.emailValidation(email: email)
            emailValidationState = AuthState.success(value: "valid")
        } catch {
            emailValidationState = AuthState.failed(reason: "")
        }
    }
}
