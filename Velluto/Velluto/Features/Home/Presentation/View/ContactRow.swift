//
//  ContactRow.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct ContactRow: View {
    let contact: Contact
    /// nil hides the check circle
    var isPicked: Bool?
    var note: LocalizedStringResource?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: VSpace.s) {
            if let isPicked {
                Image(systemName: isPicked ? VImagePath.checkCircle : VImagePath.circle)
                    .font(.system(size: VSpace.x20))
                    .foregroundStyle(isPicked ? .vAccent : .vTextSecondary)
                    .contentTransition(reduceMotion ? .opacity : .symbolEffect(.replace))
                    .frame(width: VSpace.x24, height: VSpace.x24)
                    .accessibilityHidden(true)
            }
            UserImage(size: .small, title: contact.name, imageURL: contact.imageSource)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                AppText(verbatim: contact.name, role: .subHeadline)
                AppText(verbatim: "@\(contact.username)", role: .footnote)
            }
            Spacer()
            if let note { AppText.footnote(note) }
        }
        .padding(VSpace.m)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(.vTextSecondary)
                .frame(height: 0.2)
                .padding(.horizontal, VSpace.m)
                .padding(.leading, 43)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isPicked == true ? .isSelected : [])
    }
}

#Preview("Obsidian") {
    ContactRow(contact: ConversationRoom.mock.contacts[0], isPicked: true)
        .background(.vSurface)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ContactRow(contact: ConversationRoom.mock.contacts[0], isPicked: false)
        .background(.vSurface)
        .preferredColorScheme(.light)
}
