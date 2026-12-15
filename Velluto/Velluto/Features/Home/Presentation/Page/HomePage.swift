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
    @State private var hideBar: Bool = false
    @State private var isPresented = false

    let glowSize: CGSize = CGSize(width: 420, height: 260)

    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var vm

    var body: some View {
        VStack {
            HStack {
                AppText.boldDisplay(Strings.velluto)

                Spacer()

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

                /// TODO: solve imageSource
                UserImage(size: .small, title: "AE")
                    .onTapGesture {
                        router.homePath.append(.settings)
                    }

            }
            .padding(.all, VSpace.m)

            SearchField(text: $text)

            if !vm.hasLoadedChats {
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
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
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
                .refreshable {await vm.loadChats()}
            }
        }

        .buttonStyle(.plain)
        .background(alignment: .topLeading) {
            VAmbientGlow()
                .offset(x: -VSize.glowWidth / 4, y: -VSize.glowHeight / 4)
                .ignoresSafeArea(edges: .top)
        }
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
    HomePage()
        .preferredColorScheme(.dark)
        .environment(AppRouter())
        .environment(AppContainer().chat)
}

#Preview("Pearl") {
    HomePage()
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
