//
//  EditGroupSheet.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct EditGroupSheet: View {
    let vm: GroupInfoViewModel
    @State private var name: String
    @State private var photo: Data?

    @Environment(\.dismiss) private var dismiss
    @Environment(ChatViewModel.self) private var chats

    init(vm: GroupInfoViewModel) {
        self.vm = vm
        _name = State(initialValue: vm.chat.title)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                GroupForm(name: $name, photo: $photo, imageURL: vm.chat.imageSource)
            }
            .background(.vSurface)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    BarButton(label: Strings.cancel) { dismiss() }
                }
                ToolbarItem(placement: .principal) {
                    AppText.headerName(Strings.groupEdit)
                }
                ToolbarItem(placement: .confirmationAction) {
                    BarButton(label: Strings.save, enable: !name.isBlank, onTap: save)
                }
            }
        }
        .toast(Bindable(vm).toast)
        .loadingIndicator(vm.isLoading)
        .sheetStyle()
    }

    private func save() {
        Task {
            guard await vm.edit(name: name, photo: photo) else { return }
            dismiss()
            await chats.loadChats()
        }
    }
}
