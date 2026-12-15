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
    let members: [UserDTO]
    let messages: [MessageDTO]
}

extension ConversationRoomDTO {
    func room(myId: String) -> ConversationRoom {
        let contacts = members.filter { $0.id != myId }.map(\.contact)
        let other = kind == .direct ? contacts.first : nil

        let messages = messages.reversed().map { $0.message(myId: myId) }

        return ConversationRoom(
            chat: Chat(
                id: id,
                kind: kind,
                title: other?.name ?? title ?? "",
                avatarPath: other?.avatarPath,
                lastBody: messages.last?.body,
                lastAt: messages.last?.createdAt
            ),
            contacts: contacts,
            messages: messages
        )
    }
}

