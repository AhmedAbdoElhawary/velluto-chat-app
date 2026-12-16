//
//  ChatRoom.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

struct ConversationRoom {
    let chat: Chat
    let contacts: [Contact]
    var messages: [Message]

    /// for group only
    func sender(of message: Message) -> Contact? {
        guard chat.kind == .group else { return nil }
        return contacts.first { $0.id == message.senderId }
    }
    
    mutating func upsert(_ message: Message) {
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            messages[index] = message
        } else if let index = messages.lastIndex(where: { $0.createdAt <= message.createdAt }) {
            messages.insert(message, at: index + 1)
        } else if messages.isEmpty {
            messages.append(message)
        }
        /// an edit on a message older than the loaded page is ignored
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

    var imageURL: URL? {
        switch self {
        case .existing(let chat): chat.imageSource
        case .contact(let contact): contact.imageSource
        }
    }
}

