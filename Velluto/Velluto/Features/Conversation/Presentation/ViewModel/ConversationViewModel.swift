//
//  ConversationViewModel.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation
import Observation

@Observable
final class ConversationViewModel {
    private var target: ChatTarget
    private let conversation: ConversationRepositoryProtocol
    private let sendMessageUseCase: SendMessageUseCase
    private let editMessageUseCase: EditMessageUseCase
    init(
        target: ChatTarget,
        conversation: ConversationRepositoryProtocol,
        sendMessageUseCase: SendMessageUseCase,
        editMessageUseCase: EditMessageUseCase
    ) {
        self.target = target
        self.conversation = conversation
        self.sendMessageUseCase = sendMessageUseCase
        self.editMessageUseCase = editMessageUseCase
    }

    var room: ConversationRoom?
    var draft = ""
    var toast: AppError?

    var title: String { room?.chat.title ?? target.title }
    var imageURL: URL? { room?.chat.imageSource ?? target.imageURL }

    func open() async {
        do {
            let room = try await conversation.openChat(target)
            self.room = room
            target = .existing(room.chat)
            markRead(room.chat.id)
            for await message in try await conversation.messageChanges(
                chatId: room.chat.id
            ) {
                let isNew = self.room?.messages.contains { $0.id == message.id } == false
                self.room?.upsert(message)
                if isNew, !message.isMine { markRead(room.chat.id) }
                if isNew, message.event == .joined,
                    let room = try? await conversation.openChat(target)
                { self.room = room }
            }
        } catch .cancelled {
            return
        } catch {
            toast = error
        }
    }

    /// in its own task, so leaving the chat fast doesn't cancel it
    private func markRead(_ chatId: String) {
        Task { try? await conversation.markRead(chatId: chatId) }
    }

    func send() async {
        guard let room else { return }
        let body = draft
        draft = ""
        do {
            let message = try await sendMessageUseCase.callback(
                chatId: room.chat.id,
                body: body
            )
            self.room?.upsert(message)
        } catch {
            draft = body + draft
            toast = error
        }
    }

    func edit(_ message: Message, body: String) async {
        do {
            let message = try await editMessageUseCase.callback(
                id: message.id,
                body: body
            )
            room?.upsert(message)
        } catch {
            toast = error
        }
    }

    func react(to message: Message, with reaction: Reaction?) async {
        /// shown before the server answers, and put back if it fails
        var reacted = message
        reacted.myReaction = reaction
        room?.upsert(reacted)
        do {
            let message = try await conversation.react(to: message.id, with: reaction)
            room?.upsert(message)
        } catch {
            room?.upsert(message)
            toast = error
        }
    }
}
