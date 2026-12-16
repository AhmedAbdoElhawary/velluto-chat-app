//
//  GroupInfoViewModel.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation
import Observation

@Observable
final class GroupInfoViewModel {
    private let group: GroupRepositoryProtocol
    private let editGroupUseCase: EditGroupUseCase
    init(chat: Chat, group: GroupRepositoryProtocol, editGroupUseCase: EditGroupUseCase) {
        self.chat = chat
        self.group = group
        self.editGroupUseCase = editGroupUseCase
    }

    var chat: Chat
    var members: [Member] = []
    var isLoading = false
    var toast: AppError?

    var isAdmin: Bool { members.contains { $0.isMe && $0.isAdmin } }

    func load() async {
        do {
            members = try await group.members(chatId: chat.id)
        } catch .cancelled {
            return
        } catch {
            toast = error
        }
    }

    func edit(name: String, photo: Data?) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            chat = try await editGroupUseCase.callback(chat, name: name, photo: photo)
            return true
        } catch {
            toast = error
            return false
        }
    }

    func add(_ contacts: [Contact]) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            try await group.add(contacts, chatId: chat.id)
            await load()
            return true
        } catch {
            toast = error
            return false
        }
    }

    func leave() async -> Bool {
        isLoading = true
        defer { isLoading = false }
        do {
            try await group.leave(chatId: chat.id)
            return true
        } catch {
            toast = error
            return false
        }
    }
}
