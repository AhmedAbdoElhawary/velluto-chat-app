//
//  Member.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

struct Member: Identifiable, Hashable {
    let contact: Contact
    let isAdmin: Bool
    let isMe: Bool

    var id: Contact.ID { contact.id }
}
