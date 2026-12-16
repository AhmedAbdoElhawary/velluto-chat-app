//
//  MessageHitDTO.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

nonisolated struct MessageHitDTO: Decodable {
    let messageId: String
    let chat: ChatDTO

    enum CodingKeys: String, CodingKey { case messageId = "message_id" }

    /// one flat row, the rest of the columns are the same as my_chats
    init(from decoder: any Decoder) throws {
        messageId = try decoder.container(keyedBy: CodingKeys.self).decode(String.self, forKey: .messageId)
        chat = try ChatDTO(from: decoder)
    }
}

extension MessageHitDTO {
    var hit: MessageHit { MessageHit(id: messageId, chat: chat.chat) }
}
