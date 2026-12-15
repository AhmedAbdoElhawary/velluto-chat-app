//
//  ChatRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

protocol ChatRepositoryProtocol: Sendable {
    func contacts(page: Int) async throws(AppError) -> [Contact]
    func searchContacts(page: Int, text: String) async throws(AppError) -> [Contact]
    func chats(page: Int) async throws(AppError) -> [Chat]
    func chatChanges() async throws(AppError) -> any AsyncSequence<[Chat], Never>
}
