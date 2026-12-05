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
    @State var messages: [String] = [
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
            ChatInfoBar()
            Messages(messages: $messages)
            MessageField(messages: $messages)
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

private struct MessageField: View {
    @State var text: String = ""
    let hint: LocalizedStringResource = Strings.message
    @Binding var messages: [String]

    var body: some View {
        HStack(spacing: 0) {
            TextField(
                text: $text,
                prompt: Text(hint, role: .subhead, tone: .secondary)
            ) {

            }
            .tint(.vAccent)
            .padding(.horizontal, VSpace.m)

            .frame(height: VSize.xl2)
            .background(
                .vSurface,
                in: .rect(cornerRadius: VRadius.max, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: VRadius.max, style: .continuous)
                    .stroke(.vRaised, lineWidth: 1)
            }
            .padding(.horizontal, VSpace.m)

            Button {
                messages.append(text)

            } label: {
                Image(systemName: "paperplane.fill")
                    .foregroundStyle(text.isEmpty ? .vRaised : .vGlow)
                    .padding(.trailing, VSpace.m)
            }
        }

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
    @Binding var messages: [String]

    var body: some View {
        GeometryReader { proxy in
            let messagePadding = proxy.size.width / 3

            List(Array(messages.enumerated()), id: \.offset) { index, chat in
                let iAmSender = index % 2 == 0
                ChatBubble(chat, isSent: iAmSender)
                    .transition(
                        .move(edge: .bottom)
                            .combined(with: .opacity)
                    )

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
}
#Preview("Obsidian") {
    ChatPage()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ChatPage()
        .preferredColorScheme(.light)
}
