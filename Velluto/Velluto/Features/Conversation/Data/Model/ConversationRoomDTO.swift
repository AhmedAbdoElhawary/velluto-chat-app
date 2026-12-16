//
//  ConversationRoomDTO.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

nonisolated struct ConversationRoomDTO: Decodable {
    let id: String
    let kind: ChatKind
    let title: String?
    let avatarPath: String?
    let members: [UserDTO]
    let messages: [MessageDTO]

    enum CodingKeys: String, CodingKey {
        case id, kind, title, members, messages
        case avatarPath = "avatar_path"
    }
}

extension ConversationRoomDTO {
    func room(myId: String) -> ConversationRoom {
        var contacts: [Contact] = []
        for user in members + self.messages.compactMap(\.sender)
        where user.id != myId && !contacts.contains(where: { $0.id == user.id }) {
            contacts.append(user.contact)
        }
        let other = kind == .direct ? contacts.first : nil

        let messages = messages.reversed().map { $0.message(myId: myId) }

        return ConversationRoom(
            chat: Chat(
                id: id,
                kind: kind,
                title: other?.name ?? title ?? "",
                avatarPath: other?.avatarPath ?? avatarPath?.avatarURL,
                lastBody: messages.last?.body,
                lastAt: messages.last?.createdAt
            ),
            contacts: contacts,
            messages: messages
        )
    }
}

