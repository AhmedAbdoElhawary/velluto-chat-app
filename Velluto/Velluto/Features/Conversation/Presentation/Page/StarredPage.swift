//
//  StarredPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct StarredPage: View {
    @State var vm: StarredViewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        Group {
            if let hits = vm.hits {
                if hits.isEmpty {
                    StarredEmptyView()
                } else {
                    List(hits) { hit in
                        ChatRow(chat: hit.chat)
                            .plainRow()
                            .onTapGesture {
                                router.homePath.append(.chat(chat: .existing(hit.chat), messageID: hit.id))
                            }
                            .swipeActions {
                                Button {
                                    Task { await vm.unstar(hit) }
                                } label: {
                                    Label {
                                        Text(Strings.messageUnstar)
                                    } icon: {
                                        Image(systemName: VImagePath.unstar)
                                    }
                                }
                                .tint(.vTextSecondary)
                            }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .refreshable { await vm.load() }
                }
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.vBackground)
        .navigationTitle(Text(Strings.settingsStarred))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.settingsStarred)
            }
        }
        .task { await vm.load() }
        .toast($vm.toast)
    }
}

private struct StarredEmptyView: View {
    var body: some View {
        ContentUnavailableView {
            VStack(spacing: VSpace.x24) {
                Image(systemName: VImagePath.star)
                    .font(.system(size: VSize.xxl, weight: .light))
                    .foregroundStyle(.vTextSecondary)
                    .accessibilityHidden(true)
                AppText.display(Strings.starredEmptyTitle)
            }
        } description: {
            AppText(Strings.starredEmptyBody, role: .message, tone: .secondary, lineLimit: nil)
        }
    }
}

#Preview("Obsidian") {
    NavigationStack { StarredPage(vm: AppContainer().starred()) }
        .environment(AppRouter())
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack { StarredPage(vm: AppContainer().starred()) }
        .environment(AppRouter())
        .preferredColorScheme(.light)
}
