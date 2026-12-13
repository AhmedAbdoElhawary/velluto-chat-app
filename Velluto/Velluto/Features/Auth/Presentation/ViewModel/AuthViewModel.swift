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
    private let createProfileUseCase: CreateProfileUseCase
    private let createPasswordUseCase: CreatePasswordUseCase

    init(
        emailValidation: EmailValidationUseCase,
        emailCodeValidation: EmailCodeValidationUseCase,
        usernameUseCase: UsernameAvailableUseCase,
        createProfileUseCase: CreateProfileUseCase,
        createPasswordUseCase: CreatePasswordUseCase,
    ) {
        self.emailValidation = emailValidation
        self.emailCodeValidation = emailCodeValidation
        self.usernameUseCase = usernameUseCase
        self.createProfileUseCase = createProfileUseCase
        self.createPasswordUseCase = createPasswordUseCase

    }

    // ----------------------
    var emailValidationState: AuthState<String> = AuthState.initial
    var emailCodeValidationState: AuthState<String> = AuthState.initial
    var usernameState: AuthState<Bool> = .initial
    var createProfileState: AuthState<Bool> = .initial
    var createPasswordState: AuthState<Bool> = .initial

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
        if username.isEmpty {
            usernameState = .initial
            return
        }
        usernameState = .loading
        do { try await Task.sleep(for: .milliseconds(400)) } catch { return }
        do {
            let available = try await usernameUseCase.callback(
                username: username
            )
            guard !Task.isCancelled else { return }
            usernameState = .success(value: available)
        } catch .cancelled {
            return

        } catch .custom(let error) {
            usernameState = .failed(reason: .custom(error: error))

        } catch {
            usernameState = .initial
            toast = error
        }
    }

    func createProfile(_ profile: UserProfileSetup) async {
        createProfileState = .loading
        do {
            try await createProfileUseCase.callback(profile: profile)
            createProfileState = .success(value: true)
        } catch .custom(let error) {
            createProfileState = .failed(reason: .custom(error: error))

        } catch {
            createProfileState = .initial
            toast = error
        }
    }
    func validatedPassword(password: String) -> Bool {
        do {
            let _ = try createPasswordUseCase.validate(password: password)
            return true
        } catch {
            return false
        }
    }
    func createPassword(_ password: String) async {
        createPasswordState = .loading
        do {
            try await createPasswordUseCase.callback(password: password)
            createPasswordState = .success(value: true)
        } catch .custom(let error) {
            createPasswordState = .failed(reason: .custom(error: error))

        } catch {
            createPasswordState = .initial
            toast = error
        }
    }
}
