//
//  ClearChatAlert.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

import SwiftUI

private struct ClearChatAlert: ViewModifier {
    @Binding var chat: Chat?
    let onCleared: () -> Void
    @Environment(ChatViewModel.self) private var chats

    func body(content: Content) -> some View {
        content.alert(
            Text(Strings.chatClearTitle),
            isPresented: Binding(presenting: $chat),
            presenting: chat
        ) { chat in
            Button(role: .cancel) {} label: { Text(Strings.cancel) }
            Button(role: .destructive) {
                Task {
                    if await chats.clear(chat) { onCleared() }
                }
            } label: {
                Text(Strings.chatClear)
            }
        } message: { _ in
            Text(Strings.chatClearMessage)
        }
    }
}

extension View {
    func clearChatAlert(_ chat: Binding<Chat?>, onCleared: @escaping () -> Void = {}) -> some View {
        modifier(ClearChatAlert(chat: chat, onCleared: onCleared))
    }
}

