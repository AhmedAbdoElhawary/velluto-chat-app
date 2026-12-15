//
//  ConversationRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

protocol ConversationRepositoryProtocol: Sendable {
    func openChat(_ target: ChatTarget) async throws(AppError) -> ConversationRoom
}

