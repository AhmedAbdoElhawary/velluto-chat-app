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
                Button {
                    dismiss()
                } label: {
                    AppText.headline(Strings.next)
                }.frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.horizontal, VSpace.m)

        SearchField(text: $text)

        NewGroupButton()

        List(1...1000, id: \.self) { chat in
            Button {
                router.homePath.append(.chat)
            } label: {
                UserRow()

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

    var body: some View {
        HStack(spacing: 8) {
            UserImage(size: .small)

            VStack(alignment: .leading, spacing: 0) {

                AppText.subHeadline("Elena Marchetti")

                AppText.footnote("I’ll book Volta for eight.")

            }

        }
        .padding(.horizontal, hPadding)
        .padding(.vertical, hPadding)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(.vSurface)
                .frame(height: 1)
                .padding(.horizontal, hPadding)
                .padding(.leading, circle + hPadding)
        }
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
