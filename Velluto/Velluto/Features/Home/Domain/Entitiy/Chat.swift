//
//  Chat.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

nonisolated enum ChatKind: String, Decodable {
    case direct, group
}

struct Chat: Identifiable, Hashable {
    let id: String
    let kind: ChatKind
    let title: String
    private let avatarPath: String?
    private let lastBody: String?
    private let lastAt: Date?

    init(
        id: String,
        kind: ChatKind,
        title: String,
        avatarPath: String?,
        lastBody: String?,
        lastAt: Date?
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.avatarPath = avatarPath
        self.lastBody = lastBody
        self.lastAt = lastAt
    }

    var imageSource: String { avatarPath ?? title.nameShortCut }
    var lastDate: LocalizedStringResource { lastAt?.formattedDate ?? "" }
    var lastMessage: String { lastBody ?? "" }
}

extension Chat {
    static let mock = Chat(
        id: "mock",
        kind: .direct,
        title: "Elena Marchetti",
        avatarPath: nil,
        lastBody: "I’ll book Volta for eight. Wear the grey coat.",
        lastAt: .now
    )
}
