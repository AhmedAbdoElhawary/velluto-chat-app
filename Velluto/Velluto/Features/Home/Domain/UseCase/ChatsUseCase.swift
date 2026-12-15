//
//  ChatsUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//


import Foundation

struct ChatsUseCase {
    let chat: ChatRepositoryProtocol

    func callback(page: Int) async throws(AppError) -> [Chat] {
        return try await chat.chats(page: page)
    }
}
