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
    private let emailCodeValidation: EmailCodeValidationUseCase
    private let usernameUseCase: UsernameAvailableUseCase

    init(
        emailValidation: EmailValidationUseCase,
        emailCodeValidation: EmailCodeValidationUseCase,
        usernameUseCase: UsernameAvailableUseCase,
    ) {
        self.emailValidation = emailValidation
        self.emailCodeValidation = emailCodeValidation
        self.usernameUseCase = usernameUseCase

    }

    // ----------------------
    var emailValidationState: AuthState<String> = AuthState.initial
    var emailCodeValidationState: AuthState<String> = AuthState.initial
    var usernameState: AuthState<Bool> = .initial

    var toast: AppError?
    // ----------------------

    func validateEmail(email: String) -> Bool {
        do {
            let _ = try emailValidation.validate(rawEmail: email)
            return true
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

    func verifyEmailCode(code: String, email: String) async {
        emailCodeValidationState = .loading

        do {
            _ = try await emailCodeValidation.callback(
                email: email,
                code: code
            )
            emailCodeValidationState = .success(value: "")

        } catch {
            emailCodeValidationState = .initial
            toast = error
        }
    }

    func checkUsername(_ username: String) async {
        if username.isEmpty { return usernameState = .initial }
        usernameState = .loading
        do { try await Task.sleep(for: .milliseconds(400)) } catch { return }
        do {
            let available = try await usernameUseCase.callback(
                username: username
            )
            usernameState = .success(value: available)
        } catch .custom(let error) {
            usernameState = .failed(reason: .custom(error: error))

        } catch {
            usernameState = .initial
            toast = error
        }
    }
}
