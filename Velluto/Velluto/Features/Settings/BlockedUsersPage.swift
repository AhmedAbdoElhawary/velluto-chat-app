//
//  BlockedUsers.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct BlockedUsersPage: View {
    @Environment(BlockViewModel.self) private var blocks
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpace.s) {
                AppText.footnote(Strings.blockedCount(blocks.users.count))
                    .textCase(.uppercase)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .padding(.horizontal, VSpace.m)

                VStack(spacing: 0) {
                    ForEach(blocks.users) { user in
                        BlockedRow(user: user) {
                            Task { await blocks.unblock(user) }
                        }
                    }

                }.frame(maxWidth: .infinity)

                AppText(Strings.blockedFooter, role: .footnote, lineLimit: nil)
                    .padding(.horizontal, VSpace.m)
                    .background(.vBackground)

            }
            .padding(.vertical, VSpace.m)
            .animation(
                VMotion.resolved(VMotion.counter, reduce: reduceMotion),
                value: blocks.users
            )
            .background(.vBackground)
        }
        .buttonStyle(.plain)
        .navigationTitle(Text(Strings.blockedTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.blockedTitle)
            }
        }
        .task { await blocks.load() }
        .toast(Bindable(blocks).toast)
        .background(.vBackground)
    }
}

private struct BlockedRow: View {
    let user: Contact
    let onUnblock: () -> Void

    var body: some View {
        HStack(spacing: VSpace.xm) {
            UserImage(
                size: .small,
                title: user.name,
                imageURL: user.imageSource
            )

            HStack {
                VStack(alignment: .leading, spacing: VSpace.xs) {
                    AppText(verbatim: user.name, role: .headline)
                    AppText(verbatim: "@\(user.username)", role: .subhead)
                }

                Spacer()

                Button(action: onUnblock) {
                    AppText.message(Strings.blockedUnblock)
                }
            }
            .padding(.vertical, VSpace.xm)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(.vHairline)
                    .frame(height: VSize.outline)
            }
        }
        .padding(.horizontal, VSpace.m)
        .accessibilityElement(children: .combine)
    }
}

private struct PreviewHost: View {
    private let blocks: BlockViewModel = {
        let blocks = AppContainer().blocks
                blocks.users = ConversationRoom.mockGroup.contacts
        return blocks
    }()

    var body: some View {
        NavigationStack { BlockedUsersPage() }
            .environment(blocks)
    }
}

#Preview("Obsidian") {
    PreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    PreviewHost()
        .preferredColorScheme(.light)
}
