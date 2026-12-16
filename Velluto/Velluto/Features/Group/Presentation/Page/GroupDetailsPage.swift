//
//  GroupDetailsPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct GroupDetailsPage: View {
    @Binding var draft: GroupDraft
    let onCreate: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                GroupForm(name: $draft.name, photo: $draft.photo)

                AppText.caption(Strings.groupMembers(draft.people.count))
                    .textCase(.uppercase)
                    .padding(.horizontal, VSpace.m)
                    .padding(.top, VSpace.s)

                ForEach(draft.people) { ContactRow(contact: $0) }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .background(.vSurface)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 0) {
                    AppText.headerName(Strings.newGroup)
                    AppText.timestamp(Strings.groupCount(draft.people.count, of: GroupDraft.maxPeople))
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
            ToolbarItem(placement: .confirmationAction) {
                BarButton(label: Strings.groupCreate, enable: draft.isValid, onTap: onCreate)
            }
        }
    }
}

private struct PreviewHost: View {
    @State private var draft = GroupDraft(people: ConversationRoom.mockGroup.contacts)

    var body: some View {
        NavigationStack {
            GroupDetailsPage(draft: $draft) {}
        }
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
