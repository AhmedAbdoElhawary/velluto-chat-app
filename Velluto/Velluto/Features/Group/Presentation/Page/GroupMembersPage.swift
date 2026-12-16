//
//  GroupMembersPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct GroupMembersPage: View {
    @Binding var people: [Contact]
    /// already in the group, they can't be unchecked
    var members: [Contact] = []
    let action: LocalizedStringResource
    let onAction: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var count: Int { people.count + members.count }

    var body: some View {
        ContactsList {
            if !people.isEmpty { PickedPeople(people: people, onRemove: toggle) }
        } row: { contact in
            let isMember = members.contains { $0.id == contact.id }
            let isPicked = isMember || people.contains { $0.id == contact.id }

            Button {
                toggle(contact)
            } label: {
                ContactRow(contact: contact, isPicked: isPicked)
            }
            .buttonStyle(.plain)
            .disabled(isMember || (!isPicked && count >= GroupDraft.maxPeople))
        }
        .vHaptic(VHaptic.selection, trigger: people)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 0) {
                    AppText.headerName(Strings.groupAddMembers)
                    AppText(
                        verbatim: "\(count.formatted()) / \(GroupDraft.maxPeople.formatted())",
                        role: .timestamp
                    )
                    .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
            ToolbarItem(placement: .confirmationAction) {
                BarButton(label: action, enable: !people.isEmpty, onTap: onAction)
            }
        }
    }

    private func toggle(_ contact: Contact) {
        withAnimation(VMotion.resolved(VMotion.standard, reduce: reduceMotion)) {
            if people.contains(where: { $0.id == contact.id }) {
                people.removeAll { $0.id == contact.id }
            } else {
                people.append(contact)
            }
        }
    }
}

private struct PickedPeople: View {
    let people: [Contact]
    let onRemove: (Contact) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: VSpace.s) {
                ForEach(people) { contact in
                    Button {
                        onRemove(contact)
                    } label: {
                        PickedPerson(contact: contact)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(Strings.groupRemove(contact.name)))
                    .transition(reduceMotion ? .opacity : .scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, VSpace.m)
        }
        .scrollIndicators(.hidden)
        .fixedSize(horizontal: false, vertical: true)
    }
}

private struct PickedPerson: View {
    let contact: Contact

    var body: some View {
        VStack(spacing: VSpace.xs) {
            UserImage(title: contact.name, imageURL: contact.imageSource)
                .overlay(alignment: .topTrailing) {
                    Image(systemName: VImagePath.close)
                        .font(.system(size: VSize.s, weight: .bold))
                        .foregroundStyle(.vTextPrimary)
                        .frame(width: VSize.mx, height: VSize.mx)
                        .background(.vReceived, in: .circle)
                        .padding(2)
                        .background(.vSurface, in: .circle)
                }
            AppText(verbatim: contact.name.firstName, role: .caption)
        }
        .frame(width: VSize.appIcon)
    }
}

private struct PreviewHost: View {
    @State private var people = ConversationRoom.mockGroup.contacts

    var body: some View {
        NavigationStack {
            GroupMembersPage(people: $people, action: Strings.next) {}
        }
        .environment(AppContainer().chat)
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
