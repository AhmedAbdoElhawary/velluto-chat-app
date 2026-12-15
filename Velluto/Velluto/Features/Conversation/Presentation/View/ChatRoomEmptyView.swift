//
//  ChatRoomEmptyView.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct ChatRoomEmptyView: View {
    var body: some View {
        ContentUnavailableView {
            VStack(spacing: VSpace.x24) {
                Image(systemName: VImagePath.chat)
                    .font(.system(size: VSize.xxl, weight: .light))
                    .foregroundStyle(.vTextSecondary)
                    .accessibilityHidden(true)
                AppText.display(Strings.chatRoomEmptyTitle)
            }
        } description: {
            AppText(Strings.chatRoomEmptyBody, role: .message, tone: .secondary, lineLimit: nil)
        }
    }
}

#Preview("Obsidian") {
    ChatRoomEmptyView()
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ChatRoomEmptyView()
        .background(.vBackground)
        .preferredColorScheme(.light)
}
