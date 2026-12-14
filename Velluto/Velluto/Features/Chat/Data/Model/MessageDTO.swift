//
//  MessageDTO.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Foundation

nonisolated enum MessageKind: String, Decodable {
    case text, image, video, voice, gif, file, location, contact, system
}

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
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, kind, body, latitude, longitude
        case chatId = "chat_id"
        case senderId = "sender_id"
        case mediaPath = "media_path"
        case contactId = "contact_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
