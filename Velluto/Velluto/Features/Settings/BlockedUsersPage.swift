//
//  BlockedUsers.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct BlockedUsersPage: View {
    @State private var users: [BlockedUser] = [
        BlockedUser(name: "Alessandro Bruni", username: "@ale.bruni", initials: "AB"),
        BlockedUser(name: "Davide Russo", username: "@davide", initials: "DR"),
    ]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpace.s) {
                AppText.footnote(Strings.blockedCount(users.count))
                    .textCase(.uppercase)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .padding(.horizontal, VSpace.m)

                VStack(spacing: 0) {
                    ForEach(users) { user in
                        BlockedRow(user: user) {
                            withAnimation(VMotion.resolved(VMotion.counter, reduce: reduceMotion)) {
                                users.removeAll { $0.id == user.id }
                            }
                        }
                    }
                }

                AppText(Strings.blockedFooter, role: .footnote, lineLimit: nil)
                    .padding(.horizontal, VSpace.m)
            }
            .padding(.vertical, VSpace.m)
        }
        .buttonStyle(.plain)
        .background(.vBackground)
        .navigationTitle(Text(Strings.blockedTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.blockedTitle)
            }
        }
    }
}

private struct BlockedUser: Identifiable {
    let name: String
    let username: String
    let initials: String

    var id: String { username }
}

private struct BlockedRow: View {
    let user: BlockedUser
    let onUnblock: () -> Void

    var body: some View {
        HStack(spacing: VSpace.xm) {
            /// TODO: solve imageSource
            UserImage(size: .small, imageSource: "SC")

            HStack {
                VStack(alignment: .leading, spacing: VSpace.xs) {
                    AppText(verbatim: user.name, role: .headline)
                    AppText(verbatim: user.username, role: .subhead)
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

#Preview("Obsidian") {
    NavigationStack {
        BlockedUsersPage()
    }
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        BlockedUsersPage()
    }
    .preferredColorScheme(.light)
}
