//
//  MessageHit.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

/// the chat carries the found message as its last one, so it shows in the same row
struct MessageHit: Identifiable, Hashable {
    let id: Message.ID
    let chat: Chat
}
