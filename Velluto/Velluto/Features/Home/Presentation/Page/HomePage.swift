//
//  ChatList.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import SwiftUI
import VellutoKit

struct MainSkiltone<Body: View>: View {
    let content: Body
    let title: Body
    let trailingView: Body
    let glowSize: CGSize = CGSize(width: 420, height: 260)

    @Environment(AppRouter.self) private var router

    var body: some View {
        VStack {
            HStack {
                AppText.boldDisplay(Strings.velluto)

                Spacer()

                Image(systemName: VImagePath.edit)
                    .fontWeight(.medium)
                    .font(.system(size: 18))
                    .padding(.horizontal, 8)

                AppText.subName("AR")
                    .fontWeight(.thin)
                    .frame(width: 34, height: 34)
                    .background(.vRaised, in: .circle)
                    .onTapGesture {
                        router.homePath.append(.settings)
                    }

            }
            .padding(.all, VSpace.m)

            content
        }
        .background(alignment: .topLeading) {
            VAmbientGlow(size: glowSize)
                .offset(x: -glowSize.width / 4, y: -glowSize.height / 4)
                .ignoresSafeArea(edges: .top)
        }

    }
}

struct HomePage: View {
    @State private var text: String = ""
    @State private var hideBar: Bool = false
    @State private var isPresented = false

    let glowSize: CGSize = CGSize(width: 420, height: 260)

    @Environment(AppRouter.self) private var router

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

                UserImage(size: .small)
                    .onTapGesture {
                        router.homePath.append(.settings)
                    }

            }
            .padding(.all, VSpace.m)

            SearchField(text: $text)

            List(1...1000, id: \.self) { chat in
                ChatRow()
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .onTapGesture {
                        router.homePath.append(.chat)
                    }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }

        .buttonStyle(.plain)
        .background(alignment: .topLeading) {
            VAmbientGlow()
                .offset(x: -VSize.glowWidth / 4, y: -VSize.glowHeight / 4)
                .ignoresSafeArea(edges: .top)
        }

    }
}

struct ChatRow: View {

    let hPadding: Double = VSpace.m
    let circle: Double = VSize.avatar

    @Environment(\.redactionReasons) private var redactionReasons

    var body: some View {
        HStack(spacing: 16) {
            UserImage()

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    AppText.headline("Elena Marchetti")
                    Spacer()
                    AppText.button("18:24", tone: .primary)
                        .fontWeight(.regular)
                }

                HStack {
                    AppText.subhead(
                        "I’ll book Volta for eight. Wear the grey coat. I’ll book Volta for eight. Wear the grey coat."
                    )
                    Spacer()
                    /// redacted keeps backgrounds, so the pearl badge would glow in the skeleton
                    if redactionReasons.isEmpty {
                        AppText.button("2", tone: .onAccent)
                            .padding(.horizontal, 6)
                            .frame(minWidth: 20, minHeight: 20)
                            .background(.vAccent, in: .capsule)
                    }
                }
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
    HomePage()
        .preferredColorScheme(.dark)
        .environment(AppRouter())

}

#Preview("Pearl") {
    HomePage()
        .preferredColorScheme(.light)
        .environment(AppRouter())

}
