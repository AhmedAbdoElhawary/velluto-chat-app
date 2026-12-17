//
//  ComposingBar.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

/// what the composer is replying to or editing
struct ComposingBar: View {
    let composing: Composing
    let name: String?
    let onCancel: () -> Void

    var body: some View {
        HStack(spacing: VSpace.s) {
            switch composing {
            case .reply(let message):
                MessageQuote(quote: message.quote, name: name)
            case .edit(let message):
                QuoteLine(
                    title: Text(Strings.messageEditing),
                    text: Text(verbatim: message.body ?? "")
                )
            }

            Spacer()

            Button(action: onCancel) {
                Image(systemName: VImagePath.close)
                    .font(.footnote)
                    .foregroundStyle(.vTextSecondary)
                    .frame(width: VSize.xl2, height: VSize.xl2)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(Strings.cancel))
        }
        .padding(.leading, VSpace.m)
        .padding(.trailing, VSpace.s)
        .padding(.top, VSpace.xs)
    }
}

#Preview("Obsidian") {
    ComposingBar(composing: .reply(ConversationRoom.mock.messages[4]), name: "Elena Marchetti") {}
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ComposingBar(composing: .edit(ConversationRoom.mock.messages[3]), name: nil) {}
        .background(.vBackground)
        .preferredColorScheme(.light)
}
