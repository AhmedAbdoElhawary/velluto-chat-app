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
        VStack {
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

            List(Array(messages.enumerated()), id: \.offset) { index, chat in
                ChatBubble(
                    chat,
                    isSent: index % 2 == 0
                )
                .listRowSeparator(.hidden)
                .listRowInsets(.vertical, VSpace.s)
                .listRowInsets(.horizontal, VSpace.m)
                .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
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

#Preview("Obsidian") {
    ChatPage()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ChatPage()
        .preferredColorScheme(.light)
}
