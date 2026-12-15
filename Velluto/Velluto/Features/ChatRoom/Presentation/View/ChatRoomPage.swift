//
//  BlockedUsers.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct ChatPage: View {
    @State var highlightedMessageIndex: Int?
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
        ZStack(alignment: .center) {
            VStack(spacing: 0) {
                Messages(
                    highlightedMessageIndex: $highlightedMessageIndex,
                    messages: $messages
                )
                MessageField(messages: $messages)
            }
            .background(.vBackground)

            if let index = highlightedMessageIndex {

                Rectangle()

                    .fill(.ultraThinMaterial)
                    .overlay { Color.black.opacity(0.7) }
                    .ignoresSafeArea()
                    .onTapGesture {
                        highlightedMessageIndex = nil
                    }

                GeometryReader { proxy in

                    let messagePadding = proxy.size.width / 4

                    SingleMessage(
                        message: messages[index],
                        index: index,
                        messagePadding: messagePadding,
                        highlightedMessageIndex: index,
                        maxLines: 10,
                    )
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: .center
                    )
                    .padding(.vertical, VSpace.xs)
                    .padding(.horizontal, VSpace.m)
                }
            }
        }
        .toolbar {
            if highlightedMessageIndex == nil {
                ToolbarItem(placement: .principal) { ChatInfoBar() }
            }

        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(highlightedMessageIndex != nil)
    }
}

private struct MessageField: View {
    @State var text: String = ""
    let hint: LocalizedStringResource = Strings.message
    @Binding var messages: [String]
    @Environment(\.layoutDirection) private var layoutDirection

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
            .padding(.leading, VSpace.m)
            .padding(.trailing, VSpace.s)

            Button {
                if text.isEmpty { return }
                messages.append(text)

                text = ""
            } label: {
                let isRtl = layoutDirection == .rightToLeft

                Image(systemName: "paperplane.fill")
                    .foregroundStyle(text.isEmpty ? .vRaised : .vTextPrimary)
                    .rotationEffect(.degrees(isRtl ? 135 : 45))
                    .padding(.trailing, VSpace.m)
            }
        }.padding(.bottom, VSpace.xs)

    }
}

private struct ChatInfoBar: View {
    var body: some View {
        HStack {
            UserImage(size: .small)
            AppText.headerName("Sofia Conti")
        }
        .padding(.vertical, VSpace.s)
        .padding(.leading, VSpace.m)
        //        .overlay(alignment: .bottom) {
        //            Rectangle()
        //                .fill(.vSurface)
        //                .frame(height: 1)
        //        }
    }
}

private struct Messages: View {
    @Binding var highlightedMessageIndex: Int?
    @Binding var messages: [String]

    private func scrollToLastMessage(using proxy: ScrollViewProxy) {
        guard let lastIndex = messages.indices.last else { return }

        withAnimation(.easeOut(duration: 0.5)) {
            proxy.scrollTo(lastIndex, anchor: .bottom)
        }
    }

    var body: some View {
        GeometryReader { proxy in

            let messagePadding = proxy.size.width / 4

            ScrollViewReader { scrollProxy in
                List(Array(messages.enumerated()), id: \.offset) {
                    index,
                    chat in

                    VStack {
                        if index % 5 == 0 { MessageDate() }
                        if index % 7 == 0 { NewDivider() }
                        SingleMessage(
                            message: chat,
                            index: index,
                            messagePadding: messagePadding
                        )
                    }
                    .listRowInsets(.vertical, VSpace.xs)
                    .listRowInsets(.horizontal, VSpace.m)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .onLongPressGesture {
                        withAnimation(
                            .spring(response: 0.35, dampingFraction: 0.8)
                        ) {
                            highlightedMessageIndex = index
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .onChange(of: messages.count) { _, _ in
                    scrollToLastMessage(using: scrollProxy)
                }
                .onAppear {
                    scrollToLastMessage(using: scrollProxy)
                }
            }
        }

    }
}

private struct MessageDate: View {

    var body: some View {
        Text("YESTERDAY")
            .padding(.top, VSpace.xm)
            .font(.system(size: 14))
            .foregroundColor(.vTextSecondary)
            .fontWeight(.regular)
    }
}
private struct NewDivider: View {

    var body: some View {
        HStack {
            Rectangle()
                .fill(.vGlow)
                .frame(height: 1)

            Text("New")
                .font(
                    .system(size: VSpace.xm, weight: .bold)
                )

            Rectangle()
                .fill(.vGlow)
                .frame(height: 1)
        }
    }
}
private struct SingleMessage: View {
    let message: String
    let index: Int
    let messagePadding: Double
    var highlightedMessageIndex: Int?
    var maxLines: Int? = nil

    @State var reactions: Reactions? = .heart

    var body: some View {

        let iAmSender = index % 2 == 0

        VStack {
            if highlightedMessageIndex != nil {
                ReactionBar(reactions: reactions) { reac in
                    reactions = reac
                }
            }

            let bubble = Bubble(
                message: message,
                index: index,
                maxLines: maxLines,
                reactions: $reactions
            )

            if iAmSender {
                bubble
            } else {
                GroupBubble { bubble }
            }

            if highlightedMessageIndex != nil { DropMenuOfHighlightedMessage() }

        }
        .padding(iAmSender ? .leading : .trailing, messagePadding)

    }
}

private struct GroupBubble<Content: View>: View {
    @ViewBuilder let bubble: Content

    var body: some View {
        HStack(alignment: .bottom) {
            UserImage(size: .verySmall)
                .padding(.bottom, VSpace.m)

            VStack(alignment: .leading, spacing: VSpace.xs) {
                Text("Giulia")
                    .font(.system(size: VSpace.xm, weight: .bold))
                    .foregroundColor(.vTextSecondary)

                bubble
            }
        }
    }
}

private struct Bubble: View {
    let message: String
    let index: Int
    var maxLines: Int? = nil

    @Binding var reactions: Reactions?

    var body: some View {
        let iAmSender = index % 2 == 0

        ChatBubble(message, isSent: iAmSender, maxLines: maxLines)
            .padding(iAmSender ? .leading : .trailing, VSpace.s)
            .padding(.bottom, VSpace.m)
            .overlay(
                alignment: iAmSender ? .bottomLeading : .bottomTrailing
            ) {
                if let reac = reactions?.imagePath {
                    Image(systemName: reac)
                        .font(.system(size: VSize.xm))
                        .padding(.vertical, VSpace.xs)
                        .padding(.horizontal, VSpace.xm)
                        .background(.vRaised, in: .capsule)
                        .padding(VSpace.xxs)
                        .background(.vBackground, in: .capsule)
                }
            }
            .frame(maxWidth: .infinity, alignment: iAmSender ? .trailing : .leading)
            .id(index)
    }
}

private struct DropMenuOfHighlightedMessage: View {
    var body: some View {
        VStack(spacing: 0) {
            PopupInstructionRow(
                message: "Reply",
                iconName: "arrowshape.turn.up.left"
            )
            Divider()

            PopupInstructionRow(message: "Copy", iconName: "doc.on.doc")
            Divider()

            PopupInstructionRow(message: "Star", iconName: "star")
            Divider()

            PopupInstructionRow(
                message: "Report",
                iconName: "exclamationmark.triangle"
            )
            Divider()

            PopupInstructionRow(message: "Delete", iconName: "trash")
        }
        .background(.vRaised, in: .rect(cornerRadius: VRadius.button))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.button)
                .stroke(.vHairline, lineWidth: 1)
        }
    }
}

private struct PopupInstructionRow: View {
    let message: LocalizedStringResource
    let iconName: String

    var body: some View {
        Button {

        } label: {
            HStack {
                AppText.message(message)
                Spacer()
                Image(systemName: iconName)
                    .foregroundStyle(.vTextPrimary)
            }
            .padding(.horizontal, VSpace.m)
            .padding(.vertical, VSpace.xm)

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
