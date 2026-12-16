//
//  GroupRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

protocol GroupRepositoryProtocol: Sendable {
    func create(_ draft: GroupDraft) async throws(AppError) -> Chat
    /// no photo keeps the one it has
    func update(_ chat: Chat, name: String, photo: Data?) async throws(AppError) -> Chat
    func members(chatId: String) async throws(AppError) -> [Member]
    func add(_ contacts: [Contact], chatId: String) async throws(AppError)
    func leave(chatId: String) async throws(AppError)
}
