//
//  ForwardSheet.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct ForwardSheet: View {
    let onPick: (ChatTarget) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(ChatViewModel.self) private var chats

    var body: some View {
        NavigationStack {
            ContactsList {
                if !chats.chats.isEmpty { RecentChats(onPick: onPick) }
            } row: { contact in
                Button {
                    onPick(.contact(contact))
                } label: {
                    ContactRow(contact: contact)
                }
                .buttonStyle(.plain)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    BarButton(label: Strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    AppText.headerName(Strings.messageForwardTo)
                }
            }
        }
        .sheetStyle()
    }
}

private struct RecentChats: View {
    let onPick: (ChatTarget) -> Void

    @Environment(ChatViewModel.self) private var vm

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: VSpace.s) {
                ForEach(vm.chats) { chat in
                    Button {
                        onPick(.existing(chat))
                    } label: {
                        RecentChat(chat: chat)
                    }
                    .buttonStyle(.plain)
                    .task {
                        if chat.id == vm.chats.last?.id { await vm.loadMoreChats() }
                    }
                }
            }
            .padding(.horizontal, VSpace.m)
        }
        .scrollIndicators(.hidden)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct RecentChat: View {
    let chat: Chat

    var body: some View {
        VStack(spacing: VSpace.xs) {
            UserImage(title: chat.title, imageURL: chat.imageSource)
                .accessibilityHidden(true)
            AppText(verbatim: chat.title, role: .caption)
        }
        .frame(width: VSize.appIcon)
    }
}

#Preview("Obsidian") {
    ForwardSheet { _ in }
        .environment(AppContainer().chat)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ForwardSheet { _ in }
        .environment(AppContainer().chat)
        .preferredColorScheme(.light)
}
