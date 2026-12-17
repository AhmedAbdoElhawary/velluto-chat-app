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
    let replyTo: String?
    let isForwarded: Bool
    let deletedAt: Date?
    /// deleted only for me
    let isHidden: Bool?
    /// these three come only with the whole room
    let sender: UserDTO?
    let quoted: QuotedDTO?
    let stars: [StarDTO]?

    enum CodingKeys: String, CodingKey {
        case id, kind, body, latitude, longitude, reactions, sender, quoted, stars
        case chatId = "chat_id"
        case senderId = "sender_id"
        case mediaPath = "media_path"
        case contactId = "contact_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case replyTo = "reply_to"
        case isForwarded = "is_forwarded"
        case deletedAt = "deleted_at"
        case isHidden = "is_hidden"
    }
}

nonisolated struct QuotedDTO: Decodable {
    let senderId: String
    let body: String?

    enum CodingKeys: String, CodingKey {
        case body
        case senderId = "sender_id"
    }
}

nonisolated struct StarDTO: Decodable {
    let messageId: String

    enum CodingKeys: String, CodingKey { case messageId = "message_id" }
}

nonisolated struct NewMessageDTO: Encodable {
    let chatId: String
    let body: String?
    var replyTo: String?
    var isForwarded = false

    enum CodingKeys: String, CodingKey {
        case body
        case chatId = "chat_id"
        case replyTo = "reply_to"
        case isForwarded = "is_forwarded"
    }
}

extension MessageDTO {
    func message(myId: String) -> Message {
        let isDeleted = deletedAt != nil || isHidden == true
        return Message(
            id: id,
            senderId: senderId,
            isMine: senderId == myId,
            kind: kind,
            body: isDeleted ? nil : body,
            createdAt: createdAt,
            replyTo: replyTo,
            isEdited: updatedAt != nil,
            isForwarded: isForwarded,
            isDeleted: isDeleted,
            myReaction: reactions[myId].map { Reaction(rawValue: $0) },
            othersReactions: reactions.filter { $0.key != myId }.mapValues { Reaction(rawValue: $0) }
        )
    }
}
