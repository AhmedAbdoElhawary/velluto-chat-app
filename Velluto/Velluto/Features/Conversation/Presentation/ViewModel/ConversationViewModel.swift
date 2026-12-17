//
//  ConversationViewModel.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation
import Observation

/// the message the composer is working on
enum Composing: Equatable {
    case reply(Message), edit(Message)

    var message: Message {
        switch self {
        case .reply(let message), .edit(let message): message
        }
    }
}

@Observable
final class ConversationViewModel {
    private var target: ChatTarget
    private var startID: Message.ID?
    private let conversation: ConversationRepositoryProtocol
    private let sendMessageUseCase: SendMessageUseCase
    private let editMessageUseCase: EditMessageUseCase
    init(
        target: ChatTarget,
        startID: Message.ID?,
        conversation: ConversationRepositoryProtocol,
        sendMessageUseCase: SendMessageUseCase,
        editMessageUseCase: EditMessageUseCase
    ) {
        self.target = target
        self.startID = startID
        self.conversation = conversation
        self.sendMessageUseCase = sendMessageUseCase
        self.editMessageUseCase = editMessageUseCase
    }

    var room: ConversationRoom?
    var draft = ""
    var composing: Composing?
    /// the list scrolls to it, and highlights it for a moment
    var jumpedID: Message.ID?
    var isForwarding = false
    var isReported = false
    var toast: AppError?

    /// what was typed before an edit took the field
    private var draftBeforeEdit = ""

    var title: String { room?.chat.title ?? target.title }
    var imageURL: URL? { room?.chat.imageSource ?? target.imageURL }

    func open() async {
        do {
            let room = try await loadRoom()
            target = .existing(room.chat)
            markRead(room.chat.id)
            if let startID {
                self.startID = nil
                await jump(to: startID)
            }
            for await message in try await conversation.messageChanges(
                chatId: room.chat.id
            ) {
                let isNew = self.room?.messages.contains { $0.id == message.id } == false
                self.room?.upsert(message)
                if isNew, !message.isMine { markRead(room.chat.id) }
                let isUnknownReply = message.replyTo != nil
                    && self.room?.quote(of: message) == .deleted
                if isNew, message.event == .joined || isUnknownReply {
                    _ = try? await loadRoom()
                }
            }
        } catch .cancelled {
            return
        } catch {
            toast = error
        }
    }

    private func loadRoom() async throws(AppError) -> ConversationRoom {
        var room = try await conversation.openChat(target)
        /// the older pages stay, unless I missed more than a page
        if let loaded = self.room, let first = room.messages.first,
            loaded.messages.contains(where: { $0.id == first.id })
        { room.prepend(loaded) }
        self.room = room
        return room
    }

    func jump(to id: Message.ID) async {
        guard var loaded = room else { return }
        do {
            while !loaded.messages.contains(where: { $0.id == id }) {
                let count = loaded.messages.count
                loaded.prepend(try await conversation.olderMessages(of: loaded))
                /// the chat has no more
                guard loaded.messages.count > count else { return }
            }
            room?.prepend(loaded)
            jumpedID = id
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

    func startReply(to message: Message) {
        cancelComposing()
        composing = .reply(message)
    }

    func startEdit(_ message: Message) {
        cancelComposing()
        draftBeforeEdit = draft
        draft = message.body ?? ""
        composing = .edit(message)
    }

    func cancelComposing() {
        if case .edit = composing { draft = draftBeforeEdit }
        composing = nil
    }

    func send() async {
        guard let room else { return }
        if case .edit(let message) = composing { return await edit(message) }
        let body = draft
        let reply = composing
        draft = ""
        composing = nil
        do {
            let message = try await sendMessageUseCase.callback(
                chatId: room.chat.id,
                body: body,
                replyTo: reply?.message.id
            )
            self.room?.upsert(message)
        } catch {
            draft = body + draft
            composing = composing ?? reply
            toast = error
        }
    }

    private func edit(_ message: Message) async {
        let body = draft
        cancelComposing()
        guard body != message.body else { return }
        do {
            let message = try await editMessageUseCase.callback(
                id: message.id,
                body: body
            )
            room?.upsert(message)
        } catch {
            startEdit(message)
            draft = body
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

    func toggleStar(_ message: Message) async {
        guard let isStarred = room?.starred.contains(message.id) else { return }
        showStar(!isStarred, on: message)
        do {
            try await conversation.setStar(!isStarred, on: message.id)
        } catch {
            showStar(isStarred, on: message)
            toast = error
        }
    }

    private func showStar(_ isStarred: Bool, on message: Message) {
        if isStarred {
            room?.starred.insert(message.id)
        } else {
            room?.starred.remove(message.id)
        }
    }

    /// the page changes the row itself, to animate it
    func delete(_ message: Message) async -> Bool {
        do {
            try await conversation.deleteMessage(id: message.id)
            if composing?.message.id == message.id { cancelComposing() }
            return true
        } catch {
            toast = error
            return false
        }
    }

    func report(_ message: Message) async {
        do {
            try await conversation.reportMessage(id: message.id)
            isReported = true
        } catch {
            toast = error
        }
    }

    /// nil when it failed
    func forward(_ message: Message, to target: ChatTarget) async -> Chat.ID? {
        isForwarding = true
        defer { isForwarding = false }
        do {
            return try await conversation.forward(message, to: target)
        } catch {
            toast = error
            return nil
        }
    }
}
