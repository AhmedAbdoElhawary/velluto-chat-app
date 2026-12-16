//
//  CodePage.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//

import SwiftUI
import VellutoKit

struct CodePage: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth
    private var isLoading: Bool {
        auth.emailCodeValidationState.isLoading || auth.resendCodeState.isLoading
    }

    @State private var wrongAttempts = 0
    let email: String
    let flow: CodeFlow

    func onFinished(code: String) {
        Task {
            await auth.verifyEmailCode(code: code, email: email, flow: flow)
            switch auth.emailCodeValidationState {
            case .success(let status):
                switch flow {
                case .signUp: router.open(status)
                case .reset:
                    router.authPath.append(.password(.reset(email: email)))
                }
            case .failed(.invalidCode): wrongAttempts += 1
            default: break
            }
        }
    }

    private func resend() async -> Bool {
        await auth.resendCode(email: email, flow: flow)
        return if case .success = auth.resendCodeState { true } else { false }
    }

    var body: some View {
        CodeForm(
            email: email,
            wrongAttempts: wrongAttempts,
            onComplete: onFinished,
            onResend: resend
        )
        .loadingIndicator(isLoading)
    }
}

#Preview("Obsidian") {
    NavigationStack {
        CodePage(email: "sofia@conti.studio", flow: .signUp)
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)

    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        CodePage(email: "sofia@conti.studio", flow: .signUp)
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)

    .preferredColorScheme(.light)
}
