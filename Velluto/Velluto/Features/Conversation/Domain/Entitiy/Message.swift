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
    let body: String?
    let createdAt: Date
    var myReaction: Reaction?
    var othersReactions: [Contact.ID: Reaction] = [:]

    var event: GroupEvent? { kind == .system ? GroupEvent(rawValue: body ?? "") : nil }
    var reactions: [Reaction] { [myReaction].compactMap(\.self) + othersReactions.values }
}

