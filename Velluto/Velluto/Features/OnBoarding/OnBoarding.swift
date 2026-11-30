//
//  Welcome1.swift
//  Velluto
//
//  Created by ahmed elhawary on 24/11/2026.
//

import SwiftUI
import VellutoKit

struct OnBoarding: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page: Int = 0
    private var isLastPage: Bool { page == 2 }

    var body: some View {
        VStack {
            Button {
                router.phase = .auth
            } label: {
                AppText.subhead(Strings.skip)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .trailing
            )
            .padding(.horizontal, VSpace.x24)
            .opacity(isLastPage ? 0 : 1)
            .disabled(isLastPage)

            TabView(selection: $page) {
                Welcome1().tag(0)
                Welcome2().tag(1)
                Welcome3().tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            //
            VStack {
                HStack {
                    ForEach(0..<3) { i in
                        Capsule()
                            .frame(width: i == page ? 20 : 6, height: 6)
                            .foregroundStyle(i == page ? .vAccent : .vHairline)
                    }
                }.frame(
                    maxWidth: .infinity,
                    alignment: .leading
                ).padding(.bottom, VSpace.m)
                    .animation(VMotion.resolved(VMotion.pageIndicator, reduce: reduceMotion), value: page)

                //
                PrimaryButton(label: isLastPage ? Strings.getStarted : Strings.continueText) {
                    if isLastPage {
                        router.phase = .auth
                    } else {
                        withAnimation { page += 1 }
                    }
                }
            }.padding(.horizontal, VSpace.x24)

        }
        .padding(.vertical, VSpace.x24)
        .background(.vBackground)
        .animation(VMotion.resolved(VMotion.standard, reduce: reduceMotion), value: page)

    }
}

#Preview("Obsidian") {
    OnBoarding()
        .environment(AppRouter())
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    OnBoarding()
        .environment(AppRouter())
        .preferredColorScheme(.light)
}
