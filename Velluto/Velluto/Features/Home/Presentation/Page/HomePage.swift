//
//  ChatList.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import SwiftUI
import VellutoKit

struct HomePage: View {
    @State private var text: String = ""
    @State private var isPresented = false

    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var vm

    var body: some View {
        Group {
            if !text.isBlank {
                MessageResults(text: text)
            } else if !vm.hasLoadedChats {
                ChatsSkeleton()
            } else if vm.chats.isEmpty {
                ScrollView {
                    ChatsEmptyView { isPresented = true }
                        .containerRelativeFrame(.vertical)
                }
                .refreshable { await vm.loadChats() }
            } else {
                List(vm.chats) { chat in
                    ChatRow(chat: chat)
                        .plainRow()
                        .onTapGesture {
                            router.homePath.append(.chat(chat: .existing(chat)))
                        }
                        .task {
                            if chat.id == vm.chats.last?.id {
                                await vm.loadMoreChats()
                            }
                        }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .refreshable { await vm.loadChats() }
            }
        }
        /// a list touching the bar gives it the refresh spinner, then it shows above the title
        .padding(.top, VSpace.xxs)
        .background(alignment: .topLeading) {
            VAmbientGlow()
                .offset(x: -VSize.glowWidth / 4, y: -VSize.glowHeight / 4)
                .ignoresSafeArea(edges: .top)
        }
        .background(.vBackground)
        .navigationTitle(Text(Strings.tabChats))
        .navigationBarTitleDisplayMode(.large)
        .searchable(
            text: $text,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: Text(Strings.search)
        )
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    router.homePath.append(.settings)
                } label: {
                    UserImage(
                        size: .small,
                        title: vm.profile?.name ?? "",
                        imageURL: vm.profile?.imageSource
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(Strings.tabSettings))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isPresented = true
                } label: {
                    Image(systemName: VImagePath.edit)
                }
                .accessibilityLabel(Text(Strings.newChat))
            }
            /// ios 18 has no largeTitle placement, it shows the navigationTitle
            if #available(iOS 26, *) {
                ToolbarItem(placement: .largeTitle) {
                    AppText.largeTitle(Strings.tabChats)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .sheet(isPresented: $isPresented) {
            NewChatBottomSheet(isPresented: $isPresented)
        }
        .task { await vm.loadProfile() }
        .task(id: text) { await vm.searchMessages(text) }
        .toast(Bindable(vm).toast)
    }
}

struct ChatRow: View {
    let chat: Chat
    let hPadding: Double = VSpace.m
    let circle: Double = VSize.avatar

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 16) {
            UserImage(title: chat.title, imageURL: chat.imageSource)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    AppText(verbatim: chat.title, role: .headline)
                    Spacer()
                    AppText(chat.lastDate, role: .button, tone: .primary)
                        .fontWeight(.regular)
                }

                HStack {
                    AppText(verbatim: chat.lastMessage, role: .subhead)
                    Spacer()
                    if let unreadBadge = chat.unreadBadge {
                        AppText(verbatim: unreadBadge, role: .button, tone: .onAccent)
                            .monospacedDigit()
                            .contentTransition(reduceMotion ? .opacity : .numericText())
                            .padding(.horizontal, 6)
                            .frame(minWidth: 20, minHeight: 20)
                            .background(.vAccent, in: .capsule)
                    }
                }
                .animation(
                    VMotion.resolved(VMotion.counter, reduce: reduceMotion),
                    value: chat.unreadBadge
                )
            }

        }
        .contentShape(.rect)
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
    NavigationStack { HomePage() }
        .preferredColorScheme(.dark)
        .environment(AppRouter())
        .environment(AppContainer().chat)
}

#Preview("Pearl") {
    NavigationStack { HomePage() }
        .preferredColorScheme(.light)
        .environment(AppRouter())
        .environment(AppContainer().chat)
}

//
//struct MainSkiltone<Body: View>: View {
//    let content: Body
//    let title: Body
//    let trailingView: Body
//    let glowSize: CGSize = CGSize(width: 420, height: 260)
//
//    @Environment(AppRouter.self) private var router
//
//    var body: some View {
//        VStack {
//            HStack {
//                AppText.boldDisplay(Strings.velluto)
//
//                Spacer()
//
//                Image(systemName: VImagePath.edit)
//                    .fontWeight(.medium)
//                    .font(.system(size: 18))
//                    .padding(.horizontal, 8)
//
//                AppText.subName("AR")
//                    .fontWeight(.thin)
//                    .frame(width: 34, height: 34)
//                    .background(.vRaised, in: .circle)
//                    .onTapGesture {
//                        router.homePath.append(.settings)
//                    }
//
//            }
//            .padding(.all, VSpace.m)
//
//            content
//        }
//        .background(alignment: .topLeading) {
//            VAmbientGlow(size: glowSize)
//                .offset(x: -glowSize.width / 4, y: -glowSize.height / 4)
//                .ignoresSafeArea(edges: .top)
//        }
//
//    }
//}
