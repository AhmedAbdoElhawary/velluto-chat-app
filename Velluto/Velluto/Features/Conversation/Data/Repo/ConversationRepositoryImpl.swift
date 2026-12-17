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
            let chatId = try await self.chatId(of: target)
            let myId = try await self.data.myId()
            return try await self.data.room(chatId: chatId).room(myId: myId)
        }
    }
    
    func olderMessages(of room: ConversationRoom) async throws(AppError) -> ConversationRoom {
        try await withAppError {
            let myId = try await self.data.myId()
            return try await self.data.olderRoom(chatId: room.chat.id, loaded: room.messages.count)
                .room(myId: myId)
        }
    }

    private func chatId(of target: ChatTarget) async throws -> Chat.ID {
        switch target {
        case .existing(let chat): chat.id
        case .contact(let contact): try await data.openDirectChat(userId: contact.id)
        }
    }

    func sendMessage(chatId: String, body: String, replyTo: Message.ID?) async throws(AppError) -> Message {
        try await withAppError {
            let myId = try await self.data.myId()
            let message = NewMessageDTO(chatId: chatId, body: body, replyTo: replyTo)
            return try await self.data.sendMessage(message).message(myId: myId)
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

    func forward(_ message: Message, to target: ChatTarget) async throws(AppError) -> Chat.ID {
        try await withAppError {
            let chatId = try await self.chatId(of: target)
            let copy = NewMessageDTO(chatId: chatId, body: message.body, isForwarded: true)
            _ = try await self.data.sendMessage(copy)
            return chatId
        }
    }

    func setStar(_ isStarred: Bool, on id: Message.ID) async throws(AppError) {
        try await withAppError {
            if isStarred {
                try await self.data.star(messageId: id)
            } else {
                try await self.data.unstar(messageId: id)
            }
        }
    }

    func starredMessages() async throws(AppError) -> [MessageHit] {
        try await withAppError { try await self.data.starredMessages().map(\.hit) }
    }

    func deleteMessage(id: Message.ID) async throws(AppError) {
        try await withAppError { try await self.data.deleteMessage(id: id) }
    }

    func reportMessage(id: Message.ID) async throws(AppError) {
        try await withAppError { try await self.data.reportMessage(id: id) }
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

