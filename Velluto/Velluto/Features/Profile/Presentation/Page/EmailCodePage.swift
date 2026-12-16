//
//  EmailCodePage.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct EmailCodePage: View {
    let newEmail: String
    @State var vm: ProfileViewModel
    @State private var isCurrentVerified = false

    @Environment(AppRouter.self) private var router

    private var email: String { isCurrentVerified ? newEmail : vm.email }

    var body: some View {
        CodeForm(
            email: email,
            wrongAttempts: vm.wrongCodes,
            onComplete: verify,
            onResend: resend
        )
        /// the second email starts with empty boxes and a new timer
        .id(email)
        .toast($vm.toast)
        .loadingIndicator(vm.isLoading)
    }

    private func verify(code: String) {
        Task {
            guard await vm.verifyEmailChange(email: email, code: code) else { return }
            if isCurrentVerified {
                router.homePath.removeLast(2)
            } else {
                isCurrentVerified = true
            }
        }
    }

    private func resend() async -> Bool {
        guard await vm.changeEmail(to: newEmail) != nil else { return false }
        isCurrentVerified = false
        return true
    }
}

#Preview("Obsidian") {
    NavigationStack {
        EmailCodePage(newEmail: "sofia@conti.studio", vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        EmailCodePage(newEmail: "sofia@conti.studio", vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.light)
}
