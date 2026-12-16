//
//  NewChatSheet.swift
//  Velluto
//
//  Created by ahmed elhawary on 30/11/2026.
//

//
//  ChatList.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import SwiftUI
import VellutoKit

private enum GroupStep: Hashable { case members, details }

struct NewChatBottomSheet: View {
    @Binding var isPresented: Bool
    @State private var steps: [GroupStep] = []
    @State private var draft = GroupDraft()

    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var vm

    var body: some View {
        NavigationStack(path: $steps) {
            ContactsList {
                NewGroupButton { pickMembers([]) }
            } row: { contact in
                ContactRow(contact: contact)
                    .accessibilityAddTraits(.isButton)
                    .onTapGesture { open(.contact(contact)) }
                    .onLongPressGesture(minimumDuration: 0.35) { pickMembers([contact]) }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    BarButton(label: Strings.cancel) { isPresented = false }
                }
                ToolbarItem(placement: .principal) {
                    AppText.headerName(Strings.newChat)
                }
            }
            .navigationDestination(for: GroupStep.self) { step in
                switch step {
                case .members:
                    GroupMembersPage(people: $draft.people, action: Strings.next) {
                        steps.append(.details)
                    }
                case .details:
                    GroupDetailsPage(draft: $draft, onCreate: create)
                }
            }
        }
        .toast(Bindable(vm).toast)
        .loadingIndicator(vm.isCreatingGroup)
        .sheetStyle()
    }

    private func pickMembers(_ people: [Contact]) {
        draft = GroupDraft(people: people)
        steps = [.members]
    }

    private func open(_ target: ChatTarget) {
        isPresented = false
        router.homePath.append(.chat(chat: target))
    }

    private func create() {
        Task {
            if let chat = await vm.createGroup(draft) { open(.existing(chat)) }
        }
    }
}

private struct NewGroupButton: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: VSpace.s) {
                Image(systemName: VImagePath.userGroup)
                    .foregroundStyle(.vTextPrimary)

                AppText.message(Strings.newGroup)

                Spacer()
            }
            .padding(.all, VSpace.m)
            .background(.vRaised, in: .rect(cornerRadius: VRadius.button, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, VSpace.m)
    }
}

#Preview("Obsidian") {
    NewChatBottomSheet(isPresented: .constant(true))
        .preferredColorScheme(.dark)
        .environment(AppRouter())
        .environment(AppContainer().chat)
}

#Preview("Pearl") {
    NewChatBottomSheet(isPresented: .constant(true))
        .preferredColorScheme(.light)
        .environment(AppRouter())
        .environment(AppContainer().chat)
}
