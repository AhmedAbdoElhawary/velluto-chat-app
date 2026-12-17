//
//  ChatDTO.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Foundation

nonisolated struct ChatDTO: Decodable {
    let id: String
    let kind: ChatKind
    let title: String?
    let userId: String?
    let name: String?
    let username: String?
    let avatarPath: String?
    let lastBody: String?
    let lastKind: MessageKind
    let lastSenderId: String
    /// null when its me
    let lastSenderName: String?
    let lastAt: Date
    let unreadCount: Int

    enum CodingKeys: String, CodingKey {
        case id, kind, title, name, username
        case userId = "user_id"
        case avatarPath = "avatar_path"
        case lastBody = "last_body"
        case lastKind = "last_kind"
        case lastSenderId = "last_sender_id"
        case lastSenderName = "last_sender_name"
        case lastAt = "last_at"
        case unreadCount = "unread_count"
    }
}

extension ChatDTO {
    var chat: Chat {
        Chat(
            id: id,
            kind: kind,
            title: (kind == .group ? title : name) ?? String(localized: Strings.accountDeleted),
            avatarPath: avatarPath?.avatarURL,
            lastBody: preview,
            lastAt: lastAt,
            unreadCount: unreadCount
        )
    }

    private var preview: String? {
        if lastKind == .system {
            return GroupEvent(rawValue: lastBody ?? "")
                .map { String(localized: $0.text(name: lastSenderName?.firstName)) }
        }
        guard kind == .group, let lastSenderName, let lastBody else { return lastBody }
        return "\(lastSenderName.firstName): \(lastBody)"
    }
}
