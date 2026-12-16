//
//  ProfileRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import Foundation

class ProfileRepositoryImpl: ProfileRepositoryProtocol {
    private let data: ProfileDataSource
    init(data: ProfileDataSource) { self.data = data }

    var email: String { data.email ?? "" }

    func update(
        name: String,
        about: String?,
        photo: Data?,
        oldPhoto: URL?
    ) async throws(AppError) -> Contact {
        try await withAppError {
            var path: String?
            if let photo { path = try await self.data.uploadPhoto(photo) }
            let user = try await self.data.update(
                name: name,
                about: about,
                photoPath: path
            )
            if photo != nil, let oldPhoto {
                Task { try? await self.data.removePhoto(oldPhoto) }
            }
            return user.contact
        }
    }

    func update(username: String) async throws(AppError) -> Contact {
        try await withAppError { try await self.data.update(username: username).contact }
    }

    func changeEmail(to email: String) async throws(AppError) {
        try await withAppError { try await self.data.changeEmail(to: email) }
    }

    func verifyEmailChange(email: String, code: String) async throws(AppError) {
        try await withAppError {
            try await self.data.verifyEmailChange(email: email, code: code)
        }
    }

    func checkPassword(_ password: String) async throws(AppError) {
        try await withAppError { try await self.data.checkPassword(password) }
    }

    func changePassword(to password: String) async throws(AppError) {
        try await withAppError {
            try await self.data.changePassword(to: password)
            /// the password is changed by now, going offline here shouldn't say it failed
            try? await self.data.signOutOthers()
        }
    }
}
