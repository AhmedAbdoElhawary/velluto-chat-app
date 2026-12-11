//
//  SignInPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//

import SwiftUI
import VellutoKit

struct SignInPage: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var login: String = ""
    @State private var password: String = ""
    @FocusState private var isLoginFocused: Bool
    @FocusState private var isPasswordFocused: Bool
    // TODO(ahmed): move this into the sign in ViewModel with the mock repository card, until then only the preview sets it.
    var isWrong = false
    private var isFilled: Bool { !login.isEmpty && !password.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xm) {
            AppText.display(Strings.welcomeBackTitle, lineLimit: nil)

            AppText.subhead(Strings.welcomeBackSubtitle, lineLimit: nil)
                .padding(.bottom, VSpace.m)

            FieldCard {
                TextField(
                    text: $login,
                    prompt: Text(Strings.fieldEmailOrUsername, role: .subhead)
                ) {
                }
                .keyboardType(.emailAddress)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .tint(.vAccent)
                .focused($isLoginFocused)
                .submitLabel(.next)
                .onSubmit { isPasswordFocused = true }

                PasswordField(text: $password, isFocused: $isPasswordFocused, isNew: false)
                    .submitLabel(.go)
                    .onSubmit(signIn)
            }

            Group {
                if isWrong {
                    AppText.footnote(Strings.welcomeBackWrong, tone: .error)
                }

                Button {
                    router.authPath.append(.forgotPassword)
                } label: {
                    AppText.footnote(Strings.welcomeBackForgot, tone: .primary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, VSpace.m)

            Spacer()

            PrimaryButton(label: Strings.signIn, enable: isFilled, onTap: signIn)

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
        .onAppear { isLoginFocused = true }
    }

    private func signIn() {
        guard isFilled else { return }
        withAnimation(
            reduceMotion
                ? .easeInOut(duration: VMotion.launchReducedFade)
                : VMotion.launch
        ) {
            router.phase = .main
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        SignInPage()
    }
    .environment(AppRouter())
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        SignInPage()
    }
    .environment(AppRouter())
    .preferredColorScheme(.light)
}

#Preview("Wrong details") {
    NavigationStack {
        SignInPage(isWrong: true)
    }
    .environment(AppRouter())
    .preferredColorScheme(.dark)
}
