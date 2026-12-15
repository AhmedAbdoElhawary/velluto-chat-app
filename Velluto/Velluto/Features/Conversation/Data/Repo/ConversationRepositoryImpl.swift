//
//  ConversationRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

class ConversationRepositoryImpl: ConversationRepositoryProtocol {
    private let data: ConversationDataSource
    init(data: ConversationDataSource) { self.data = data }

    func openChat(_ target: ChatTarget) async throws(AppError) -> ConversationRoom {
        try await withAppError {
            let chatId = switch target {
            case .existing(let chat): chat.id
            case .contact(let contact): try await self.data.openDirectChat(userId: contact.id)
            case .newGroup(let contacts):
                try await self.data.createGroup(title: target.title, userIds: contacts.map(\.id))
            }
            let myId = try await self.data.myId()
            return try await self.data.room(chatId: chatId).room(myId: myId)
        }
    }
    
    func sendMessage(chatId: String, body: String) async throws(AppError) -> Message {
        try await withAppError {
            let myId = try await self.data.myId()
            return try await self.data.sendMessage(chatId: chatId, body: body).message(myId: myId)
        }
    }

    func editMessage(id: Message.ID, body: String) async throws(AppError) -> Message {
        try await withAppError {
            let myId = try await self.data.myId()
            return try await self.data.editMessage(id: id, body: body).message(myId: myId)
        }
    }

    func react(to id: Message.ID, with reaction: Reaction?) async throws(AppError) -> Message {
        try await withAppError {
            let myId = try await self.data.myId()
            return try await self.data.react(messageId: id, reaction: reaction?.rawValue)
                .message(myId: myId)
        }
    }

    func markRead(chatId: String) async throws(AppError) {
        try await withAppError { try await self.data.markRead(chatId: chatId) }
    }

    func messageChanges(chatId: String) async throws(AppError) -> any AsyncSequence<Message, Never> {
        try await withAppError {
            let myId = try await self.data.myId()
            
            return self.data.messageChanges(chatId: chatId).map { await $0.message(myId: myId) }
        }
    }
}

