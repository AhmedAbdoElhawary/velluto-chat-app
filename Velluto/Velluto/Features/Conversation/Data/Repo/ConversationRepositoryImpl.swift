//
//  ConversationRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

class ConversationRepositoryImpl: ConversationRepositoryProtocol {
    private let data: ConversationDataSource
    init(data: ConversationDataSource) { self.data = data }

    func openChat(_ target: ChatTarget) async throws(AppError) -> ConversationRoom {
        try await withAppError {
            let chatId = switch target {
            case .existing(let chat): chat.id
            case .contact(let contact): try await self.data.openDirectChat(userId: contact.id)
            }
            let myId = try await self.data.myId()
            return try await self.data.room(chatId: chatId).room(myId: myId)
        }
    }
}

