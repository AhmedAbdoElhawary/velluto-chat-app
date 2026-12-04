//
//  BlockedUsers.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct ChatPage: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        VStack {
            ChatInfoBar()
            Messages()
        }

        .background(.vBackground)
        .navigationBarBackButtonHidden()
        .simultaneousGesture(
            DragGesture(minimumDistance: 20).onEnded { value in
                let isRightSwipe =
                    value.translation.width > 80
                    && abs(value.translation.height) < 50
                if isRightSwipe { dismiss() }
            }
        )
    }
}
private struct ChatInfoBar: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        HStack(spacing: VSpace.s) {
            Image(systemName: "chevron.backward")
                .padding(.trailing, VSpace.s)
                .onTapGesture {
                    dismiss()
                }

            UserImage(size: .small)

            AppText.headerName("Sofia Conti")

            Spacer()
        }
        .padding(.vertical, VSpace.s)
        .padding(.leading, VSpace.m)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(.vSurface)
                .frame(height: 1)
        }
    }
}

private struct Messages: View {
    @State var messagePadding: Double = 0
    let messages: [LocalizedStringResource] = [
        "The Rothko catalogue finally arrived.",
        "Heavier than I expected. Like a tombstone, but nicer. Heavier than I expected. Like a tombstone, but nicer.",
        "The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.",
        "Heavier than I expected.",
        "The Rothko catalogue finally arrived.",
        "Heavier than I expected. Like a tombstone, but nicer. Heavier than I expected. Like a tombstone, but nicer.",
        "The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.",
        "The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.The Rothko catalogue finally arrived. The Rothko catalogue finally arrived. The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.The Rothko catalogue finally arrived. The Rothko catalogue finally arrived.",
    ]
    var body: some View {
        List(Array(messages.enumerated()), id: \.offset) { index, chat in
            let iAmSender = index % 2 == 0
            ChatBubble(   chat, isSent: iAmSender )
            .onGeometryChange(for: CGFloat.self) { proxy in
                   proxy.size.width
               } action: { newWidth in
                   messagePadding = newWidth / 3
               }
           
               .padding(iAmSender ? .leading : .trailing, messagePadding)
            .listRowSeparator(.hidden)
            .listRowInsets(.vertical, VSpace.xs)
            .listRowInsets(.horizontal, VSpace.m)
            .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}
#Preview("Obsidian") {
    ChatPage()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ChatPage()
        .preferredColorScheme(.light)
}
