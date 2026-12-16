//
//  CreateGroupUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

struct CreateGroupUseCase {
    let group: GroupRepositoryProtocol

    func callback(_ draft: GroupDraft) async throws(AppError) -> Chat {
        guard draft.isValid else { throw .invalidInput }
        var draft = draft
        draft.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return try await group.create(draft)
    }
}
