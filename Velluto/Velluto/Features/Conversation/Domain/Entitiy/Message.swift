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

struct Message: Identifiable, Hashable {
    let id: String
    let senderId: String
    let isMine: Bool
    let kind: MessageKind
    let body: String?
    let createdAt: Date
}

