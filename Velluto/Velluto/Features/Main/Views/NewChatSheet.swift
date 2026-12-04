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
    @State private var isPresented = false

    let glowSize: CGSize = CGSize(width: 420, height: 260)

    @Environment(AppRouter.self) private var router

    var body: some View {
        Image(systemName: VImagePath.edit)
            .fontWeight(.medium)
            .font(.system(size: 18))
            .padding(.horizontal, 8).onTapGesture { isPresented = true }
            .sheet(isPresented: $isPresented) {
                NewChatBottomSheet()
                    .presentationDetents([.large])
                    .presentationCornerRadius(VRadius.sheet)
                    .presentationBackground(.vSurface)
            }

    }
}

struct NewChatBottomSheet: View {
    @State private var text: String = ""
    @State private var isGrouped: Bool = false

    @Environment(\.dismiss) private var dismiss
    @Environment(AppRouter.self) private var router

    var body: some View {
        BottomSheetDash()

        AppText.headerName(Strings.newChat)
            .frame(maxWidth: .infinity, alignment: .center)
            .overlay {
                Button {
                    dismiss()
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

        List(1...1000, id: \.self) { chat in

            UserRow(isGrouped: $isGrouped)
                .onLongPressGesture(minimumDuration: 0.35) {
                    withAnimation {
                        isGrouped = !isGrouped
                    }
                }.listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)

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
    let hPadding: Double = VSpace.m
    let circle: Double = VSize.avatar
    @Binding var isGrouped: Bool
    @State var selected: Bool = false
    @Environment(AppRouter.self) private var router

    var body: some View {
        HStack(spacing: 8) {
            if isGrouped { SelectedCircle(selected: $selected) }

            UserImage(size: .small)

            VStack(alignment: .leading, spacing: 0) {

                AppText.subHeadline("Elena Marchetti")

                AppText.footnote("I’ll book Volta for eight.")

            }
            Spacer()
        }
        .padding(.horizontal, hPadding)
        .padding(.vertical, hPadding)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(.vTextSecondary)
                .frame(height: 0.2)
                .padding(.horizontal, hPadding)
                .padding(.leading, 43)
        }
        .onTapGesture {
            if isGrouped {
                selected = !selected
            } else {
                router.homePath.append(.chat)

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

}

#Preview("Pearl") {
    Test()
        .preferredColorScheme(.light)
        .environment(AppRouter())

}
