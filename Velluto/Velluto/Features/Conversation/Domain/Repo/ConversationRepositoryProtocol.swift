//
//  ConversationRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

protocol ConversationRepositoryProtocol: Sendable {
    func openChat(_ target: ChatTarget) async throws(AppError) -> ConversationRoom
    func sendMessage(chatId: String, body: String) async throws(AppError) -> Message
    // new way for defining, stricited for the id of message not any string
    func editMessage(id: Message.ID, body: String) async throws(AppError) -> Message
    /// nil removes my reaction
    func react(to id: Message.ID, with reaction: Reaction?) async throws(AppError) -> Message
    func markRead(chatId: String) async throws(AppError)
    func messageChanges(chatId: String) async throws(AppError) -> any AsyncSequence<Message, Never>
}

