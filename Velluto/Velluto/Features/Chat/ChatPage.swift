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
                if text.isEmpty {return}
                    messages.append(text)
                
                text = ""
            } label: {
                let isRtl = layoutDirection == .rightToLeft

                Image(systemName: "paperplane.fill")
                    .foregroundStyle(text.isEmpty ? .vRaised : .vTextPrimary)
                    .rotationEffect(.degrees(isRtl ? 135 : 45))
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

    private func scrollToLastMessage(using proxy: ScrollViewProxy) {
        guard let lastIndex = messages.indices.last else { return }

        withAnimation(.easeOut(duration: 0.5)) {
            proxy.scrollTo(lastIndex, anchor: .bottom)
        }
        
    }
    
    var body: some View {
        GeometryReader { proxy in

            let messagePadding = proxy.size.width / 3

            ScrollViewReader { scrollProxy in
                List(Array(messages.enumerated()), id: \.offset) {
                    index,
                    chat in

                    let iAmSender = index % 2 == 0

                    ChatBubble(chat, isSent: iAmSender)
                        .id(index)
                        .padding(
                            iAmSender ? .leading : .trailing,
                            messagePadding
                        )
                        .listRowSeparator(.hidden)
                        .listRowInsets(.vertical, VSpace.xs)
                        .listRowInsets(.horizontal, VSpace.m)
                        .listRowBackground(Color.clear)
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

#Preview("Obsidian") {
    ChatPage()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ChatPage()
        .preferredColorScheme(.light)
}
