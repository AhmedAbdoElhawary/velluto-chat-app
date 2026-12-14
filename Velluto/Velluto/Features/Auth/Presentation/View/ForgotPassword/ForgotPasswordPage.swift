//
//  ForgotPasswordPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//

import SwiftUI
import VellutoKit

struct ForgotPasswordPage: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth
    @State private var email: String = ""
    @FocusState private var isFocused: Bool
    var noPassword = false
    private var isValid: Bool { auth.validateEmail(email: email) }
    private var isLoading: Bool { auth.resetEmailState.isLoading }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xm) {
            AppText.display(Strings.forgotTitle, lineLimit: nil)

            AppText.subhead(
                noPassword ? Strings.forgotNoPasswordSubtitle : Strings.forgotSubtitle,
                lineLimit: nil
            )
            .padding(.bottom, VSpace.m)

            FieldCard {
                EmailField(text: $email)
                    .focused($isFocused)
                    .submitLabel(.send)
                    .onSubmit(sendCode)
            }

            Spacer()

            PrimaryButton(label: Strings.forgotSendCode, enable: isValid, onTap: sendCode)

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
        .onAppear { isFocused = true }
        .loadingIndicator(isLoading)
    }

    private func sendCode() {
        guard isValid else { return }
        Task {
            await auth.sendResetCode(email: email)
            if case .success(let email) = auth.resetEmailState {
                router.authPath.append(.code(email: email, flow: .reset))
            }
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        ForgotPasswordPage()
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        ForgotPasswordPage()
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .preferredColorScheme(.light)
}

#Preview("No password") {
    NavigationStack {
        ForgotPasswordPage(noPassword: true)
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .preferredColorScheme(.dark)
}
