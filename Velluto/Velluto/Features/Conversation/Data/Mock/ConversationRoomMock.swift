//
//  ConversationRoomMock.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

extension ConversationRoom {
    static let mock = ConversationRoom(
        chat: .mockForLoading,
        contacts: [.elena],
        messages: [
            .mock("1", from: .elena, "The Rothko catalogue finally arrived.", daysAgo: 1),
            .mock("2", from: .elena, "Heavier than I expected. Like a tombstone, but nicer.", daysAgo: 1),
            .mock("3", "Ha. Keep it on the table for Sunday.", daysAgo: 1),
            .mock("4", "Shall we go Thursday instead?", daysAgo: 1),
            .mock("deleted", from: .elena, nil),
            .mock("5", from: .elena, "Thursday works."),
            .mock("6", from: .elena, "I’ll book Volta for eight. Wear the grey coat."),
        ]
    )

    static let mockGroup = ConversationRoom(
        chat: Chat(
            id: "mockGroup",
            kind: .group,
            title: "Studio Nero",
            avatarPath: nil,
            lastBody: "On it. I’ll share by tonight.",
            lastAt: .now
        ),
        contacts: [.giulia, .luca],
        messages: [
            .mock("1", from: .giulia, "Client moved the review to Friday morning."),
            .mock("2", from: .luca, "Then the boards need to be printed Thursday."),
            .mock("3", from: .luca, "@Sofia can you take the typography pass?"),
            .mock("4", "On it. I’ll share by tonight."),
        ]
    )
}

private extension Contact {
    static let elena = mock("elena", name: "Elena Marchetti")
    static let giulia = mock("giulia", name: "Giulia")
    static let luca = mock("luca", name: "Luca")

    static func mock(_ id: String, name: String) -> Contact {
        Contact(id: id, name: name, username: id, about: nil, avatarPath: nil)
    }
}

private extension Message {
    /// no sender means it's mine
    static func mock(
        _ id: String,
        from sender: Contact? = nil,
        _ body: String?,
        daysAgo: Int = 0
    ) -> Message {
        Message(
            id: id,
            senderId: sender?.id ?? "me",
            isMine: sender == nil,
            kind: .text,
            body: body,
            createdAt: Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now)!,
            isDeleted: body == nil
        )
    }
}

extension ConversationViewModel {
    static func preview(_ room: ConversationRoom) -> ConversationViewModel {
        let vm = AppContainer().conversation(.existing(room.chat))
        vm.room = room
        return vm
    }
}
