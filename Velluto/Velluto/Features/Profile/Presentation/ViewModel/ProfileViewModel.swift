//
//  ProfileViewModel.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import Foundation
import Observation

@Observable
final class ProfileViewModel {
    private let profile: ProfileRepositoryProtocol
    private let editProfileUseCase: EditProfileUseCase
    private let emailValidation: EmailValidationUseCase
    private let changePasswordUseCase: ChangePasswordUseCase
    init(
        profile: ProfileRepositoryProtocol,
        editProfileUseCase: EditProfileUseCase,
        emailValidation: EmailValidationUseCase,
        changePasswordUseCase: ChangePasswordUseCase
    ) {
        self.profile = profile
        self.editProfileUseCase = editProfileUseCase
        self.emailValidation = emailValidation
        self.changePasswordUseCase = changePasswordUseCase
        email = profile.email
    }

    var email: String
    var wrongCodes = 0
    var isLoading = false
    var toast: AppError?

    func loadEmail() {
        email = profile.email
    }

    func edit(name: String, about: String, photo: Data?, oldPhoto: URL?) async -> Contact? {
        isLoading = true
        defer { isLoading = false }
        do {
            return try await editProfileUseCase.callback(
                name: name,
                about: about,
                photo: photo,
                oldPhoto: oldPhoto
            )
        } catch {
            toast = error
            return nil
        }
    }

    func edit(username: String) async -> Contact? {
        isLoading = true
        defer { isLoading = false }
        do {
            return try await profile.update(username: username)
        } catch {
            toast = error
            return nil
        }
    }

    /// gives back the email cleaned, the codes are checked against it
    func changeEmail(to rawEmail: String) async -> String? {
        isLoading = true
        defer { isLoading = false }
        do {
            let email = try emailValidation.validate(rawEmail: rawEmail)
            try await profile.changeEmail(to: email)
            return email
        } catch {
            toast = error
            return nil
        }
    }

    func verifyEmailChange(email: String, code: String) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            try await profile.verifyEmailChange(email: email, code: code)
            return true
        } catch .invalidCode {
            wrongCodes += 1
            return false
        } catch {
            toast = error
            return false
        }
    }

    func changePassword(current: String, new: String) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            try await changePasswordUseCase.callback(current: current, new: new)
            return true
        } catch {
            toast = error
            return false
        }
    }
    
    func checkPassword(_ password: String) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            try await profile.checkPassword(password)
            return true
        } catch .invalidCredentials {
            toast = .custom(error: Strings.passwordWrong)
            return false
        } catch {
            toast = error
            return false
        }
    }
}
