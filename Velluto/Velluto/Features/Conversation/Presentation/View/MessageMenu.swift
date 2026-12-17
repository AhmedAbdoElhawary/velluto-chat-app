//
//  MessageMenu.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

enum MessageAction {
    case reply, copy, forward, star, unstar, edit, report, delete

    static func all(for message: Message, isStarred: Bool) -> [MessageAction] {
        var actions: [MessageAction] = [.reply, .copy, .forward, isStarred ? .unstar : .star]
        if message.canEdit { actions.append(.edit) }
        if !message.isMine { actions.append(.report) }
        return actions + [.delete]
    }

    var title: LocalizedStringResource {
        switch self {
        case .reply: Strings.messageReply
        case .copy: Strings.messageCopy
        case .forward: Strings.messageForward
        case .star: Strings.messageStar
        case .unstar: Strings.messageUnstar
        case .edit: Strings.messageEdit
        case .report: Strings.messageReport
        case .delete: Strings.messageDelete
        }
    }

    var icon: String {
        switch self {
        case .reply: VImagePath.reply
        case .copy: VImagePath.copy
        case .forward: VImagePath.forward
        case .star: VImagePath.star
        case .unstar: VImagePath.unstar
        case .edit: VImagePath.pencil
        case .report: VImagePath.report
        case .delete: VImagePath.delete
        }
    }
}

struct MessageMenu: View {
    let actions: [MessageAction]
    let onPick: (MessageAction) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(actions, id: \.self) { action in
                Button {
                    onPick(action)
                } label: {
                    MenuRow(action: action)
                }
                .buttonStyle(.plain)

                if action != actions.last { Divider() }
            }
        }
        .background(.vRaised, in: .rect(cornerRadius: VRadius.button, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.button, style: .continuous)
                .stroke(.vHairline, lineWidth: VSize.outline)
        }
    }
}

private struct MenuRow: View {
    let action: MessageAction

    var body: some View {
        HStack {
            AppText.message(action.title)
            Spacer()
            Image(systemName: action.icon)
                .foregroundStyle(.vTextPrimary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, VSpace.m)
        .padding(.vertical, VSpace.xm)
        .contentShape(.rect)
    }
}

#Preview("Obsidian") {
    MessageMenu(actions: MessageAction.all(for: ConversationRoom.mock.messages[0], isStarred: false)) { _ in }
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    MessageMenu(actions: MessageAction.all(for: ConversationRoom.mock.messages[2], isStarred: true)) { _ in }
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.light)
}
