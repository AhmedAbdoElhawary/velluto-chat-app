//
//  ChatRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

class ChatRepositoryImpl: ChatRepositoryProtocol {
    private let data: ChatDataSource
    init(data: ChatDataSource) { self.data = data }

    func profile() async throws(AppError) -> Contact {
        try await withAppError {
            try await self.data.profile().contact
        }
    }

    func contacts(page: Int) async throws(AppError) -> [Contact] {
        try await withAppError {
            try await self.data.users(page: page).map(\.contact)
        }
    }

    func searchContacts(page: Int, text: String) async throws(AppError) -> [Contact] {
        try await withAppError {
            try await self.data.searchUsers(page: page, text: text).map(\.contact)
        }
    }
    
    func searchMessages(_ text: String) async throws(AppError) -> [MessageHit] {
        try await withAppError {
            try await self.data.searchMessages(text).map(\.hit)
        }
    }

    func chats(page: Int) async throws(AppError) -> [Chat] {
        try await withAppError {
            try await self.data.chats(page: page).map(\.chat)
        }
    }

    func chatChanges() async throws(AppError) -> any AsyncSequence<[Chat], Never> {
        try await withAppError {
            try await self.data.chatChanges().map { @MainActor in $0.map(\.chat) }
        }
    }
    
    func clearChat(id: Chat.ID) async throws(AppError) {
    try await withAppError { try await self.data.clearChat(id: id) }
    }
}
