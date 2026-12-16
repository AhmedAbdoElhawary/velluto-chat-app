//
//  MessageDTO.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Foundation

nonisolated struct MessageDTO: Decodable {
    let id: String
    let chatId: String
    let senderId: String
    let kind: MessageKind
    let body: String?
    let mediaPath: String?
    let latitude: Double?
    let longitude: Double?
    let contactId: String?
    let createdAt: Date
    let updatedAt: Date?
    /// user id to reaction
    let reactions: [String: String]
    let sender: UserDTO?

    enum CodingKeys: String, CodingKey {
        case id, kind, body, latitude, longitude, reactions, sender
        case chatId = "chat_id"
        case senderId = "sender_id"
        case mediaPath = "media_path"
        case contactId = "contact_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

extension MessageDTO {
    func message(myId: String) -> Message {
        Message(
            id: id,
            senderId: senderId,
            isMine: senderId == myId,
            kind: kind,
            body: body,
            createdAt: createdAt,
            myReaction: reactions[myId].map { Reaction(rawValue: $0) },
            othersReactions: reactions.filter { $0.key != myId }.mapValues { Reaction(rawValue: $0) }
        )
    }
}
