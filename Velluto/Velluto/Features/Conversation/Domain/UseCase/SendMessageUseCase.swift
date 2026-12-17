//
//  SendMessageUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

struct SendMessageUseCase {
    let conversation: ConversationRepositoryProtocol

    func callback(chatId: String, body: String, replyTo: Message.ID?) async throws(AppError) -> Message {
        let body = body.trimmingCharacters(in: .whitespacesAndNewlines)
        return try await conversation.sendMessage(chatId: chatId, body: body, replyTo: replyTo)
    }
}

