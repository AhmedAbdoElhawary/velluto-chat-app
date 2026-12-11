//
//  CreateAccountPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//

import SwiftUI
import VellutoKit

struct CreateAccountPage: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth
    @State private var email: String = ""
    @FocusState private var isFocused: Bool
    private var isValid: Bool { auth.validateEmail(email: email) }
    private var isLoading: Bool { auth.emailValidationState.isLoading }

    var body: some View {
        @Bindable var auth = auth

        VStack(alignment: .leading, spacing: VSpace.xm) {
            AppText.display(Strings.createAccountTitle, lineLimit: nil)

            AppText.subhead(Strings.createAccountSubtitle, lineLimit: nil)
                .padding(.bottom, VSpace.m)

            FieldCard {
                EmailField(text: $email)
                    .focused($isFocused)
                    .submitLabel(.continue)
                    .onSubmit(next)
            }

            Spacer()

            PrimaryButton(
                label: Strings.continueText,
                enable: isValid,
                onTap: next
            )

            AppText(markdown: Strings.createAccountTerms, role: .caption)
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(Strings.signIn) {
                    router.authPath.append(.signIn)
                }
            }
        }
        .onAppear { isFocused = true }
        .loadingIndicator(isLoading)
        .toast($auth.toast)
    }

    private func next() {
        Task {
            await auth.sendEmail(email: email)
            if case .success = auth.emailValidationState {
                router.authPath.append(.code(email: email, flow: .signUp))
            }
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        CreateAccountPage()
    }
    .environment(AppRouter())
    .environment(AppContainer().emailValid)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        CreateAccountPage()
    }
    .environment(AppRouter())
    .environment(AppContainer().emailValid)
    .preferredColorScheme(.light)
}
