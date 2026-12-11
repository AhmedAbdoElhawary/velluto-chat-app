//
//  ForgotPasswordPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//

import SwiftUI
import VellutoDomain
import VellutoKit

struct ForgotPasswordPage: View {
    @Environment(AppRouter.self) private var router
    @State private var email: String = ""
    @FocusState private var isFocused: Bool
//    private var isValid: Bool { Email.isValid(email) }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xm) {
            AppText.display(Strings.forgotTitle, lineLimit: nil)

            AppText.subhead(Strings.forgotSubtitle, lineLimit: nil)
                .padding(.bottom, VSpace.m)

            FieldCard {
                EmailField(text: $email)
                    .focused($isFocused)
                    .submitLabel(.send)
                    .onSubmit(sendCode)
            }

            Spacer()

//            PrimaryButton(label: Strings.forgotSendCode, enable: isValid, onTap: sendCode)

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
        .onAppear { isFocused = true }
    }

    private func sendCode() {
//        guard isValid else { return }
        router.authPath.append(.code(email: email, flow: .reset))
    }
}

#Preview("Obsidian") {
    NavigationStack {
        ForgotPasswordPage()
    }
    .environment(AppRouter())
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        ForgotPasswordPage()
    }
    .environment(AppRouter())
    .preferredColorScheme(.light)
}
