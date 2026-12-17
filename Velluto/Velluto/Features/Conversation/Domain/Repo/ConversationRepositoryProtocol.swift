//
//  ConversationRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

protocol ConversationRepositoryProtocol: Sendable {
    func openChat(_ target: ChatTarget) async throws(AppError) -> ConversationRoom
    /// the page before the loaded messages
    func olderMessages(of room: ConversationRoom) async throws(AppError) -> ConversationRoom
    func sendMessage(chatId: String, body: String, replyTo: Message.ID?) async throws(AppError) -> Message
    // new way for defining, stricited for the id of message not any string
    func editMessage(id: Message.ID, body: String) async throws(AppError) -> Message
    /// nil removes my reaction
    func react(to id: Message.ID, with reaction: Reaction?) async throws(AppError) -> Message
    /// returns the chat it went to
    func forward(_ message: Message, to target: ChatTarget) async throws(AppError) -> Chat.ID
    func setStar(_ isStarred: Bool, on id: Message.ID) async throws(AppError)
    func starredMessages() async throws(AppError) -> [MessageHit]
    /// mine is deleted for everyone, one from someone else only for me
    func deleteMessage(id: Message.ID) async throws(AppError)
    func reportMessage(id: Message.ID) async throws(AppError)
    func markRead(chatId: String) async throws(AppError)
    func messageChanges(chatId: String) async throws(AppError) -> any AsyncSequence<Message, Never>
}

