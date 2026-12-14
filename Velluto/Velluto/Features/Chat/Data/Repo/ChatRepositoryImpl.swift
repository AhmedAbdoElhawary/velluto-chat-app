//
//  ChatRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

class ChatRepositoryImpl: ChatRepositoryProtocol {
    private let data: ChatDataSource
    init(data: ChatDataSource) { self.data = data }

    func contacts(page: Int) async throws(AppError) -> [Contact] {
        try await withAppError {
            try await self.data.users(page: page).map(\.contact)
        }
    }

    func searchContacts(page: Int, username: String) async throws(AppError) -> [Contact] {
        try await withAppError {
            try await self.data.searchUsers(page: page, username: username).map(\.contact)
        }
    }
}
