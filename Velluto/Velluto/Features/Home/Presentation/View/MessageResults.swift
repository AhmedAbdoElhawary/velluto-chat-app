//
//  MessageResults.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct MessageResults: View {
    let text: String

    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var vm

    var body: some View {
        if let hits = vm.hits {
            if hits.isEmpty {
                ContentUnavailableView.search(text: text)
            } else {
                List {
                    AppText.caption(Strings.searchMessages(hits.count))
                        .textCase(.uppercase)
                        .padding(.horizontal, VSpace.m)
                        .padding(.top, VSpace.s)
                        .plainRow()

                    ForEach(hits) { hit in
                        ChatRow(chat: hit.chat)
                            .plainRow()
                            .onTapGesture {
                                router.homePath.append(.chat(chat: .existing(hit.chat)))
                            }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
