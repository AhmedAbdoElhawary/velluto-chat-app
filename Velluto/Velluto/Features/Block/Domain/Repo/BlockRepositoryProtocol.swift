//
//  BlockRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

protocol BlockRepositoryProtocol: Sendable {
    func blockedUsers() async throws(AppError) -> [Contact]
    func block(id: Contact.ID) async throws(AppError)
    func unblock(id: Contact.ID) async throws(AppError)
    /// sends a copy of their last messages
    func report(id: Contact.ID) async throws(AppError)
}
