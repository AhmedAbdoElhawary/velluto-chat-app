//
//  ContactsList.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct ContactsList<Header: View, Row: View>: View {
    @ViewBuilder let header: Header
    @ViewBuilder let row: (Contact) -> Row

    @State private var text = ""
    @Environment(ChatViewModel.self) private var vm

    var body: some View {
        VStack(spacing: VSpace.s) {
            SearchField(text: $text)

            header

            List(vm.contacts) { contact in
                row(contact)
                    .task {
                        if contact.id == vm.contacts.last?.id {
                            await vm.loadMore()
                        }
                    }
                    .plainRow()
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .padding(.top, VSpace.s)
        .background(.vSurface)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: text) { await vm.search(text) }
    }
}
