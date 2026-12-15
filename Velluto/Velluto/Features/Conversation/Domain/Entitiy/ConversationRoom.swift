//
//  ChatRoom.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

struct ConversationRoom {
    let chat: Chat
    let contacts: [Contact]
    let messages: [Message]

    /// for group only
    func sender(of message: Message) -> Contact? {
        guard chat.kind == .group else { return nil }
        return contacts.first { $0.id == message.senderId }
    }
}

/// a contact may have no chat yet, so there is no chat id to open with
enum ChatTarget: Hashable {
    case existing(Chat)
    case contact(Contact)

    var title: String {
        switch self {
        case .existing(let chat): chat.title
        case .contact(let contact): contact.name
        }
    }
}

