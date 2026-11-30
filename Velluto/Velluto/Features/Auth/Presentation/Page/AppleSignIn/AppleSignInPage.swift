//
//  AppleSignInPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct AppleSignInPage: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AppText.display(Strings.signInTitle, lineLimit: nil)
                .padding(.bottom, VSpace.xm)

            AppText.subhead(Strings.signInSubtitle, lineLimit: nil)

            Spacer()

            /// custom button until the backend, the system one paints pure white
            PrimaryButton(label: Strings.signInApple, icon: VImagePath.apple) {
                router.authPath.append(.profileSetup)
            }
            .padding(.bottom, VSpace.xm)

            AppText(markdown: Strings.signInTerms, role: .caption)
                .multilineTextAlignment(.center)
                .tint(.vTextSecondary)
                .frame(maxWidth: .infinity)

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
    }
}

#Preview("Obsidian") {
    AppleSignInPage()
        .environment(AppRouter())
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    AppleSignInPage()
        .environment(AppRouter())
        .preferredColorScheme(.light)
}
