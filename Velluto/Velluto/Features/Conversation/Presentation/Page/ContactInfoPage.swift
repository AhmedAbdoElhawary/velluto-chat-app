//
//  ContactInfoPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct ContactInfoPage: View {
    let contact: Contact
    /// nil when it's opened from a group
    var chat: Chat?

    @State private var clearing: Chat?
    @State private var isReporting = false
    @State private var isBlocking = false

    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var chats
    @Environment(BlockViewModel.self) private var blocks

    private var name: String { contact.name.firstName }
    private var isBlocked: Bool { blocks.isBlocked(contact) }

    var body: some View {
        ScrollView {
            VStack(spacing: VSpace.m) {
                InfoHeader(
                    title: contact.name,
                    imageURL: contact.imageSource,
                    subtitle: Text(verbatim: "@\(contact.username)")
                )
                .padding(.bottom, VSpace.s)

                Button(action: message) {
                    VStack(spacing: VSpace.xs) {
                        Image(systemName: VImagePath.message)
                            .foregroundStyle(.vTextPrimary)
                            .accessibilityHidden(true)
                        AppText.footnote(Strings.message, tone: .primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, VSpace.xm)
                    .background(.vSurface, in: .rect(cornerRadius: VRadius.group, style: .continuous))
                }

                if let about = contact.about, !about.isBlank {
                    VStack(alignment: .leading, spacing: VSpace.xs) {
                        AppText.footnote(Strings.contactAbout)
                        AppText(verbatim: about, lineLimit: nil)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.all, VSpace.m)
                    .background(.vSurface, in: .rect(cornerRadius: VRadius.group, style: .continuous))
                    .accessibilityElement(children: .combine)
                }

                SettingsGroup {
                    if let chat {
                        Button { clearing = chat } label: {
                            SettingsRow(Strings.chatClear, icon: VImagePath.delete) {}
                        }
                    }

                    Button { isReporting = true } label: {
                        SettingsRow(Strings.contactReport(name), icon: VImagePath.report) {}
                    }

                    Button(action: toggleBlock) {
                        SettingsRow(
                            isBlocked ? Strings.blockedUnblock : Strings.contactBlock(name),
                            icon: VImagePath.blocked
                        ) {}
                    }
                }
            }
            .padding(.all, VSpace.m)
        }
        .buttonStyle(.plain)
        .background(.vBackground)
        .navigationBarTitleDisplayMode(.inline)
        .clearChatAlert($clearing) { router.homePath = [] }
        .alert(Text(Strings.contactReportTitle(name)), isPresented: $isReporting) {
            Button(role: .cancel) {} label: { Text(Strings.cancel) }
            Button(role: .destructive) { report(andBlock: false) } label: {
                Text(Strings.messageReport)
            }
            if !isBlocked {
                Button(role: .destructive) { report(andBlock: true) } label: {
                    Text(Strings.contactReportAndBlock)
                }
            }
        } message: {
            Text(Strings.contactReportMessage)
        }
        .alert(Text(Strings.contactBlockTitle(name)), isPresented: $isBlocking) {
            Button(role: .cancel) {} label: { Text(Strings.cancel) }
            Button(role: .destructive) {
                Task { await blocks.block(contact) }
            } label: {
                Text(Strings.contactBlock(name))
            }
        } message: {
            Text(Strings.contactBlockMessage)
        }
        .alert(Text(Strings.messageReported), isPresented: Bindable(blocks).isReported) {}
        .toast(Bindable(blocks).toast)
        .toast(Bindable(chats).toast)
        .loadingIndicator(blocks.isLoading)
    }

    private func toggleBlock() {
        if isBlocked {
            Task { await blocks.unblock(contact) }
        } else {
            isBlocking = true
        }
    }

    private func report(andBlock: Bool) {
        Task { await blocks.report(contact, andBlock: andBlock) }
    }

    private func message() {
        if case .groupInfo? = router.homePath.dropLast().last {
            router.homePath.append(.chat(chat: .contact(contact)))
        } else {
            _ = router.homePath.popLast()
        }
    }
}

#Preview("Obsidian") {
    ContactInfoPage(contact: ConversationRoom.mock.contacts[0])
        .environment(AppRouter())
        .environment(AppContainer().chat)
        .environment(AppContainer().blocks)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ContactInfoPage(contact: ConversationRoom.mock.contacts[0])
        .environment(AppRouter())
        .environment(AppContainer().chat)
        .environment(AppContainer().blocks)
        .preferredColorScheme(.light)
}
