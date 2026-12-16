//
//  GroupEvent.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

/// the body of a system message, it's about the one who sent it
enum GroupEvent: String {
    case created, joined, left

    /// no name means it's me
    func text(name: String?) -> LocalizedStringResource {
        switch self {
        case .created: name.map { Strings.groupCreated($0) } ?? Strings.groupCreatedMe
        case .joined: name.map { Strings.groupJoined($0) } ?? Strings.groupJoinedMe
        case .left: name.map { Strings.groupLeft($0) } ?? Strings.groupLeftMe
        }
    }
}
