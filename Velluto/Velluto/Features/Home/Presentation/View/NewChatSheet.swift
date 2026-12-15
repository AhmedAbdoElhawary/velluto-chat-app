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
                        dismiss()
                    } label: {
                        AppText.headline(Strings.next)
                    }.frame(maxWidth: .infinity, alignment: .trailing)
                }

            }
            .padding(.horizontal, VSpace.m)

        SearchField(text: $text)

        if !isGrouped { NewGroupButton() }

        List(vm.contacts) { contact in

            UserRow(
                isPresented: $isPresented,
                contact: contact,
                isGrouped: $isGrouped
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
    var body: some View {

        Button {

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
    @State private var selected = false
    @Environment(AppRouter.self) private var router

    var body: some View {
        HStack(spacing: VSpace.s) {
            if isGrouped { SelectedCircle(selected: $selected) }
            UserImage(size: .small, imageSource: contact.imageSource)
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
        .accessibilityAddTraits(selected ? .isSelected : [])
        .onTapGesture {
            if isGrouped {
                selected.toggle()
            } else {
                isPresented = false
                router.homePath.append(.chat(chat: .contact(contact)))
            }
        }
    }
}

private struct SelectedCircle: View {
    @Binding var selected: Bool

    var body: some View {
        Button {
            selected = !selected
        } label: {
            if selected {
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
