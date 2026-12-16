//
//  GroupInfoPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct GroupInfoPage: View {
    @State var vm: GroupInfoViewModel
    @State private var isEditing = false
    @State private var isAdding = false
    @State private var isLeaving = false
    @State private var picked: [Contact] = []

    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var chats

    private var subtitle: Text {
        vm.members.isEmpty ? Text(Strings.group) : Text(Strings.groupSubtitle(vm.members.count))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpace.m) {
                InfoHeader(title: vm.chat.title, imageURL: vm.chat.imageSource, subtitle: subtitle)
                    .padding(.bottom, VSpace.s)

                if !vm.members.isEmpty {
                    AppText.caption(Strings.groupMembers(vm.members.count))
                        .textCase(.uppercase)
                        .padding(.horizontal, VSpace.m)

                    VStack(spacing: 0) {
                        if vm.isAdmin { AddMembersButton(onTap: startAdding) }
                        ForEach(vm.members) { MemberRow(member: $0) }
                    }
                    .background(.vSurface, in: .rect(cornerRadius: VRadius.group, style: .continuous))
                }

                LeaveButton { isLeaving = true }
                    .confirmationDialog(
                        Text(Strings.groupLeaveTitle),
                        isPresented: $isLeaving,
                        titleVisibility: .visible
                    ) {
                        Button(role: .destructive, action: leave) {
                            Text(Strings.groupLeave)
                        }
                    } message: {
                        Text(vm.isAdmin ? Strings.groupLeaveAdminMessage : Strings.groupLeaveMessage)
                    }
            }
            .padding(.all, VSpace.m)
        }
        .buttonStyle(.plain)
        .background(.vBackground)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if vm.isAdmin {
                ToolbarItem(placement: .topBarTrailing) {
                    BarButton(label: Strings.codeEdit) { isEditing = true }
                }
            }
        }
        .sheet(isPresented: $isEditing) { EditGroupSheet(vm: vm) }
        .sheet(isPresented: $isAdding) {
            NavigationStack {
                GroupMembersPage(
                    people: $picked,
                    members: vm.members.filter { !$0.isMe }.map(\.contact),
                    action: Strings.groupAdd,
                    onAction: add
                )
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        BarButton(label: Strings.cancel) { isAdding = false }
                    }
                }
            }
            .toast($vm.toast)
            .loadingIndicator(vm.isLoading)
            .sheetStyle()
        }
        .toast($vm.toast)
        .loadingIndicator(vm.isLoading)
        .task { await vm.load() }
    }

    private func startAdding() {
        picked = []
        isAdding = true
    }

    private func add() {
        Task {
            if await vm.add(picked) { isAdding = false }
        }
    }

    private func leave() {
        Task {
            guard await vm.leave() else { return }
            router.homePath = []
            await chats.loadChats()
        }
    }
}

private struct AddMembersButton: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: VSpace.s) {
                Image(systemName: VImagePath.invite)
                    .foregroundStyle(.vTextPrimary)
                    .frame(width: UserImageSize.small.side, height: UserImageSize.small.side)
                    .background(.vRaised, in: .circle)
                    .accessibilityHidden(true)
                AppText.message(Strings.groupAddMembers)
                Spacer()
            }
            .padding(VSpace.m)
            .contentShape(.rect)
        }
    }
}

private struct MemberRow: View {
    let member: Member

    var body: some View {
        let row = ContactRow(
            contact: member.contact,
            note: member.isAdmin ? Strings.groupAdmin : nil
        )

        if member.isMe {
            row
        } else {
            NavigationLink(value: HomeRoute.contactInfo(member.contact)) { row }
        }
    }
}

private struct LeaveButton: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: VSpace.s) {
                Image(systemName: VImagePath.blocked)
                    .foregroundStyle(.vTextPrimary)
                    .accessibilityHidden(true)
                AppText.message(Strings.groupLeave)
            }
            .frame(maxWidth: .infinity)
            .padding(.all, VSpace.m)
            .contentShape(.rect)
            .overlay {
                RoundedRectangle(cornerRadius: VRadius.button, style: .continuous)
                    .stroke(.vHairline, lineWidth: VSize.outline)
            }
        }
    }
}

private struct PreviewHost: View {
    private let vm: GroupInfoViewModel = {
        let room = ConversationRoom.mockGroup
        let vm = AppContainer().groupInfo(room.chat)
        vm.members = room.contacts.map {
            Member(contact: $0, isAdmin: $0 == room.contacts[0], isMe: $0 == room.contacts[0])
        }
        return vm
    }()

    var body: some View {
        NavigationStack {
            GroupInfoPage(vm: vm)
        }
        .environment(AppRouter())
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
