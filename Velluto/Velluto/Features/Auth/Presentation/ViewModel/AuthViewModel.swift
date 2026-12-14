//
//  AuthState.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Observation

@Observable
final class AuthViewModel {
    private let auth: AuthRepositoryProtocol
    private let emailValidation: EmailValidationUseCase
    private let emailCodeValidation: EmailCodeValidationUseCase
    private let usernameUseCase: UsernameAvailableUseCase
    private let createProfileUseCase: CreateProfileUseCase
    private let createPasswordUseCase: CreatePasswordUseCase
    private let signInUseCase: SignInUseCase

    init(
        auth: AuthRepositoryProtocol,
        emailValidation: EmailValidationUseCase,
        emailCodeValidation: EmailCodeValidationUseCase,
        usernameUseCase: UsernameAvailableUseCase,
        createProfileUseCase: CreateProfileUseCase,
        createPasswordUseCase: CreatePasswordUseCase,
        signInUseCase: SignInUseCase,
    ) {
        self.auth = auth
        self.emailValidation = emailValidation
        self.emailCodeValidation = emailCodeValidation
        self.usernameUseCase = usernameUseCase
        self.createProfileUseCase = createProfileUseCase
        self.createPasswordUseCase = createPasswordUseCase
        self.signInUseCase = signInUseCase
    }

    // ----------------------
    var emailValidationState: AuthState<String> = AuthState.initial
    var emailCodeValidationState: AuthState<AccountStatus> = AuthState.initial
    var resendCodeState: AuthState<Bool> = .initial
    var usernameState: AuthState<Bool> = .initial
    var createProfileState: AuthState<AccountStatus> = .initial
    var createPasswordState: AuthState<Bool> = .initial
    var signInState: AuthState<AccountStatus> = .initial
    var resetEmailState: AuthState<String> = .initial
    var deleteAccountState: AuthState<Bool> = .initial

    var toast: AppError?
    // ----------------------

    /// no session or no network on a new device both land on onboarding
    func launchStatus() async -> AccountStatus {
        let status = (try? await auth.accountStatus()) ?? .signedOut
        
        if status == .needsPassword || status == .needsProfile {
            return .signedOut
        } else {
            return status
        }
    }

    func notFirstTimeForOpen() {
        auth.isFirstTime()
    }

    func signedOutEvents() -> AsyncStream<Void> {
        auth.signedOutEvents()
    }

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

    func verifyEmailCode(code: String, email: String, flow: CodeFlow) async {
        emailCodeValidationState = .loading

        do {
            let status = try await emailCodeValidation.callback(
                email: email,
                code: code,
                flow: flow
            )
            emailCodeValidationState = .success(value: status)

        } catch .invalidCode {
            emailCodeValidationState = .failed(reason: .invalidCode)

        } catch {
            emailCodeValidationState = .initial
            toast = error
        }
    }

    func resendCode(email: String, flow: CodeFlow) async {
        resendCodeState = .loading
        do {
            switch flow {
            case .signUp: try await auth.emailValidation(email: email)
            case .reset: try await auth.resetPassword(email: email)
            }
            resendCodeState = .success(value: true)
        } catch {
            resendCodeState = .initial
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
            let status = try await createProfileUseCase.callback(
                profile: profile
            )
            createProfileState = .success(value: status)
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

    func signIn(login: String, password: String) async {
        signInState = .loading
        do {
            let status = try await signInUseCase.callback(
                login: login,
                password: password
            )
            signInState = .success(value: status)
        } catch .invalidCredentials {
            signInState = .failed(reason: .invalidCredentials)

        } catch .noPassword {
            signInState = .failed(reason: .noPassword)

        } catch {
            signInState = .initial
            toast = error
        }
    }

    func sendResetCode(email: String) async {
        resetEmailState = .loading
        do {
            let email = try emailValidation.validate(rawEmail: email)
            try await auth.resetPassword(email: email)
            resetEmailState = .success(value: email)
        } catch {
            resetEmailState = .initial
            toast = error
        }
    }

    func signOut() async {
        await auth.signOut()
    }

    func deleteAccount() async {
        deleteAccountState = .loading
        do {
            try await auth.deleteAccount()
            deleteAccountState = .success(value: true)
        } catch {
            deleteAccountState = .initial
            toast = error
        }
    }
}
