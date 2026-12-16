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

    @Environment(AppRouter.self) private var router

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
            }
            .padding(.all, VSpace.m)
        }
        .buttonStyle(.plain)
        .background(.vBackground)
        .navigationBarTitleDisplayMode(.inline)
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
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ContactInfoPage(contact: ConversationRoom.mock.contacts[0])
        .environment(AppRouter())
        .preferredColorScheme(.light)
}
