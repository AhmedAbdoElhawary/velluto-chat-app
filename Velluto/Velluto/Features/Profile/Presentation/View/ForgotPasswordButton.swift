//
//  ForgotPasswordButton.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

import SwiftUI
import VellutoKit

struct ForgotPasswordButton: View {
    @State private var isForgotten = false
    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        Button {
            isForgotten = true
        } label: {
            AppText.footnote(Strings.welcomeBackForgot, tone: .primary)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, VSpace.m)
        .alert(Text(Strings.welcomeBackForgot), isPresented: $isForgotten) {
            Button(role: .cancel) {} label: {
                Text(Strings.cancel)
            }
            Button(action: resetPassword) {
                Text(Strings.settingsSignOut)
            }
        } message: {
            Text(Strings.passwordForgotMessage)
        }
    }

    /// a reset always ends at sign in, so it runs in the auth stack
    private func resetPassword() {
        Task {
            await auth.signOut()
            router.open(.signedOut)
            router.authPath = [.signIn, .forgotPassword(noPassword: false)]
        }
    }
}

#Preview("Obsidian") {
    ForgotPasswordButton()
        .environment(AppRouter())
        .environment(AppContainer().auth)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ForgotPasswordButton()
        .environment(AppRouter())
        .environment(AppContainer().auth)
        .preferredColorScheme(.light)
}
