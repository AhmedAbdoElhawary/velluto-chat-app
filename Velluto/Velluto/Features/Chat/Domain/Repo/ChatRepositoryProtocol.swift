//
//  ChatRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

protocol ChatRepositoryProtocol: Sendable {
    func contacts(page: Int) async throws(AppError) -> [Contact]
    func searchContacts(page: Int, username: String) async throws(AppError) -> [Contact]
}
