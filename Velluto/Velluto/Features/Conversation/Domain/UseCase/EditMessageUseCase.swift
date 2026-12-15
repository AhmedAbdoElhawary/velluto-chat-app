//
//  EditMessageUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

struct EditMessageUseCase {
    let conversation: ConversationRepositoryProtocol

    func callback(id: Message.ID, body: String) async throws(AppError) -> Message {
        let body = body.trimmingCharacters(in: .whitespacesAndNewlines)
        return try await conversation.editMessage(id: id, body: body)
    }
}

