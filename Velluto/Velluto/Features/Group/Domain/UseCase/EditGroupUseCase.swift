//
//  EditGroupUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

struct EditGroupUseCase {
    let group: GroupRepositoryProtocol

    func callback(_ chat: Chat, name: String, photo: Data?) async throws(AppError) -> Chat {
        guard !name.isBlank else { throw .invalidInput }
        return try await group.update(
            chat,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            photo: photo
        )
    }
}
