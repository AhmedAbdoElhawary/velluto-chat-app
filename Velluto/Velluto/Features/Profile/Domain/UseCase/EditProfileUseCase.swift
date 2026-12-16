//
//  EditProfileUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import Foundation

struct EditProfileUseCase {
    let profile: ProfileRepositoryProtocol

    func callback(
        name: String,
        about: String,
        photo: Data?,
        oldPhoto: URL?
    ) async throws(AppError) -> Contact {
        guard !name.isBlank else { throw .invalidInput }
        return try await profile.update(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            about: about.isBlank ? nil : about.trimmingCharacters(in: .whitespacesAndNewlines),
            photo: photo,
            oldPhoto: oldPhoto
        )
    }
}
