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
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var login: String = ""
    @State private var password: String = ""
    @FocusState private var isLoginFocused: Bool
    @FocusState private var isPasswordFocused: Bool
    private var isFilled: Bool { !login.isEmpty && !password.isEmpty }
    private var isLoading: Bool { auth.signInState.isLoading }
    private var isWrong: Bool {
        if case .failed(.invalidCredentials) = auth.signInState { true } else { false }
    }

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
                    router.authPath.append(.forgotPassword(noPassword: false))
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
        /// the view model outlives this page, a wrong try shouldn't greet the next visit
        .onDisappear { if isWrong { auth.signInState = .initial } }
        .loadingIndicator(isLoading)
    }

    private func signIn() {
        guard isFilled else { return }
        Task {
            await auth.signIn(login: login, password: password)
            switch auth.signInState {
            case .success(let status):
                withAnimation(
                    reduceMotion
                        ? .easeInOut(duration: VMotion.launchReducedFade)
                        : VMotion.launch
                ) {
                    router.open(status)
                }
            case .failed(.noPassword):
                router.authPath.append(.forgotPassword(noPassword: true))
            default: break
            }
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        SignInPage()
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        SignInPage()
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .preferredColorScheme(.light)
}

#Preview("Wrong details") {
    let auth = AppContainer().auth
    auth.signInState = .failed(reason: .invalidCredentials)
    return NavigationStack {
        SignInPage()
    }
    .environment(AppRouter())
    .environment(auth)
    .preferredColorScheme(.dark)
}
