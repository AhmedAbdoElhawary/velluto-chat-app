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

private struct Test: View {
    @State private var text: String = ""
    @State private var hideBar: Bool = false
    @State private var isPresented: Bool = false

    let glowSize: CGSize = CGSize(width: 420, height: 260)

    @Environment(AppRouter.self) private var router

    var body: some View {
        Image(systemName: VImagePath.edit)
            .fontWeight(.medium)
            .font(.system(size: 18))
            .padding(.horizontal, 8).onTapGesture { isPresented = true }
            .sheet(isPresented: $isPresented) {
                NewChatBottomSheet(isPresented: $isPresented)
                    .presentationDetents([.large])
                    .presentationCornerRadius(VRadius.sheet)
                    .presentationBackground(.vSurface)
            }

    }
}

struct NewChatBottomSheet: View {
    @State private var text: String = ""
    @State private var isGrouped: Bool = false
    @State private var selected: [Contact] = []
    @Binding var isPresented: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var vm

    var body: some View {
        BottomSheetDash()

        AppText.headerName(Strings.newChat)
            .frame(maxWidth: .infinity, alignment: .center)
            .overlay {
                Button {
                    if isGrouped {
                        withAnimation {
                            isGrouped = false
                        }
                    } else {
                        dismiss()
                    }
                } label: {
                    AppText.headline(Strings.cancel)
                }.frame(maxWidth: .infinity, alignment: .leading)
                if isGrouped {
                    Button {
                        router.homePath.append(.chat(chat: .newGroup(selected)))
                        dismiss()
                    } label: {
                        AppText.headline(Strings.next)
                    }
                    .disabled(selected.isEmpty)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }

            }
            .padding(.horizontal, VSpace.m)

        SearchField(text: $text)

        if !isGrouped { NewGroupButton(isGrouped: $isGrouped) }

        List(vm.contacts) { contact in

            UserRow(
                isPresented: $isPresented,
                contact: contact,
                isGrouped: $isGrouped,
                selected: $selected
            )
            .onLongPressGesture(minimumDuration: 0.35) {
                withAnimation {
                    isGrouped = !isGrouped
                }
            }
            .task {
                if contact.id == vm.contacts.last?.id {
                    await vm.loadMore()
                }
            }
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .task(id: text) {
            await vm.search(text)
        }
        .onChange(of: isGrouped) { selected = [] }
        .toast(Bindable(vm).toast)

    }
}

private struct BottomSheetDash: View {
    var body: some View {
        Rectangle()
            .fill(.vHairline)
            .frame(width: 40, height: 5)
            .cornerRadius(VRadius.bubble)
            .padding(.top, VSpace.s)

    }
}

private struct NewGroupButton: View {
    @Binding var isGrouped: Bool

    var body: some View {

        Button {
            withAnimation{
                isGrouped = true
            }
        } label: {
            HStack(spacing: VSpace.s) {
                Image(systemName: VImagePath.userGroup)
                    .foregroundStyle(.vTextPrimary)

                AppText.message(Strings.newGroup)

                Spacer()
            }
            .padding(.all, VSpace.m)
            .background(.vRaised, in: .rect(cornerRadius: VRadius.button))

        }.padding(.horizontal, VSpace.m)
    }
}

private struct UserRow: View {
    @Binding var isPresented: Bool
    let contact: Contact
    @Binding var isGrouped: Bool
    @Binding var selected: [Contact]
    @Environment(AppRouter.self) private var router

    private var isSelected: Bool { selected.contains(contact) }

    var body: some View {
        HStack(spacing: VSpace.s) {
            if isGrouped { SelectedCircle(isSelected: isSelected) }
            UserImage(size: .small, title: contact.name, imageURL: contact.imageSource)
            VStack(alignment: .leading, spacing: 0) {
                AppText(verbatim: contact.name, role: .subHeadline)
                AppText(verbatim: "@\(contact.username)", role: .footnote)
            }
            Spacer()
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
        // nice catch from claude: that for voice over for blinds people
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .onTapGesture {
            if isGrouped {
                if isSelected {
                    selected.removeAll { $0 == contact }
                } else {
                    selected.append(contact)
                }
            } else {
                isPresented = false
                router.homePath.append(.chat(chat: .contact(contact)))
            }
        }
    }
}

private struct SelectedCircle: View {
    let isSelected: Bool

    var body: some View {
        Group {
            if isSelected {
                Image(systemName: VImagePath.checkCircle)
                    .font(.system(size: VSpace.x20))
                    .foregroundStyle(.vAccent)

            } else {

                Circle()
                    .fill(.vSurface)
                    .strokeBorder(.vTextSecondary, lineWidth: 1)
                    .frame(width: VSpace.x20, height: VSpace.x20)
            }

        }
        .frame(width: VSpace.x24, height: VSpace.x24)

    }
}

#Preview("Obsidian") {
    Test()
        .preferredColorScheme(.dark)
        .environment(AppRouter())
        .environment(AppContainer().chat)

}

#Preview("Pearl") {
    Test()
        .preferredColorScheme(.light)
        .environment(AppRouter())
        .environment(AppContainer().chat)

}
