//
//  Message.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

nonisolated enum MessageKind: String, Decodable {
    case text, image, video, voice, gif, file, location, contact, system
}

/// one of the main six by name, or a custom one by its icon name
struct Reaction: Hashable {
    let rawValue: String
}

struct Message: Identifiable, Hashable {
    let id: String
    let senderId: String
    let isMine: Bool
    let kind: MessageKind
    /// nil when it's deleted
    var body: String?
    let createdAt: Date
    var replyTo: Message.ID?
    var isEdited = false
    var isForwarded = false
    var isDeleted = false
    var myReaction: Reaction?
    var othersReactions: [Contact.ID: Reaction] = [:]

    var event: GroupEvent? { kind == .system ? GroupEvent(rawValue: body ?? "") : nil }
    var reactions: [Reaction] { [myReaction].compactMap(\.self) + othersReactions.values }
    /// a forwarded one is not my words
    var canEdit: Bool { isMine && kind == .text && !isForwarded }
    var quote: Quote { Quote(senderId: senderId, isMine: isMine, body: body) }
}

/// what a reply shows of the message it points at
struct Quote: Hashable {
    let senderId: String
    let isMine: Bool
    /// nil when it's deleted
    let body: String?

    static let deleted = Quote(senderId: "", isMine: false, body: nil)
}

