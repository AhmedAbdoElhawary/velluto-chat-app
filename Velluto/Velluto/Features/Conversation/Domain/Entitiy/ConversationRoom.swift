//
//  ChatRoom.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

struct ConversationRoom {
    let chat: Chat
    var contacts: [Contact]
    var messages: [Message]
    var starred: Set<Message.ID> = []
    /// the replied messages by id, they may be older than the loaded page
    var quotes: [Message.ID: Quote] = [:]

    /// for group only
    func sender(of message: Message) -> Contact? {
        guard chat.kind == .group else { return nil }
        return contacts.first { $0.id == message.senderId }
    }
    
    /// nil when it isn't a reply
    func quote(of message: Message) -> Quote? {
        guard let id = message.replyTo else { return nil }
        return messages.first { $0.id == id }?.quote ?? quotes[id] ?? .deleted
    }

    func name(of quote: Quote) -> String? {
        contacts.first { $0.id == quote.senderId }?.name
    }

    /// the row stays, and reads "Message deleted"
    mutating func delete(_ id: Message.ID) {
        starred.remove(id)
        quotes[id] = nil
        guard let index = messages.firstIndex(where: { $0.id == id }) else { return }
        messages[index].body = nil
        messages[index].isDeleted = true
    }

    mutating func prepend(_ older: ConversationRoom) {
        let loaded = Set(messages.map(\.id))
        let added = older.messages.filter { !loaded.contains($0.id) }
        messages = added + messages
        contacts += older.contacts.filter { contact in !contacts.contains { $0.id == contact.id } }
        starred.formUnion(older.starred.intersection(added.map(\.id)))
        quotes.merge(older.quotes) { current, _ in current }
    }

    mutating func upsert(_ message: Message) {
        if message.isDeleted { starred.remove(message.id) }
        if quotes[message.id] != nil { quotes[message.id] = message.quote }
        if let index = messages.firstIndex(where: { $0.id == message.id }) {
            /// one deleted only for me still changes for the others
            if !messages[index].isDeleted { messages[index] = message }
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

