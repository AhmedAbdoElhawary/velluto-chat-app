//
//  AuthState.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Observation

@Observable
final class AuthViewModel {
    private let emailValidation: EmailValidationUseCase
    init(emailValidation: EmailValidationUseCase) { self.emailValidation = emailValidation }

    // ----------------------
    var emailValidationState: AuthState<String> = AuthState.initial
    var toast: AppError?
    // ----------------------
    func validateEmail(email: String) -> Bool {
        do {
            let _ = try emailValidation.validate(rawEmail: email)
            return true;
        } catch {
           return false
        }
    }
    
    func sendEmail(email: String) async {
        emailValidationState = .loading

        do {
            let valid = try await emailValidation.callback(rawEmail: email)
            emailValidationState = .success(value: valid)
            
        } catch .invalidEmail {
            emailValidationState = .failed(reason: .invalidEmail)

        } catch {
            emailValidationState = .initial
            toast = error
        }
    }
}
