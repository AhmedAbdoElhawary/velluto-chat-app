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
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AuthViewModel.self) private var auth
    private var isLoading: Bool {
        auth.emailCodeValidationState.isLoading || auth.resendCodeState.isLoading
    }

    @State private var resends = 0
    @State private var wrongAttempts = 0
    @State private var secondsLeft = Self.resendSeconds
    let email: String
    let flow: CodeFlow

    private static let resendSeconds = 60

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

    private func resend() {
        Task {
            await auth.resendCode(email: email, flow: flow)
            if case .success = auth.resendCodeState { resends += 1 }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AppText.display(Strings.codeTitle)
                .padding(.bottom, VSpace.xm)

            HStack(spacing: VSpace.xs) {
                AppText.subhead(Strings.codeSubtitle(email))
                Button {
                    dismiss()
                } label: {
                    AppText.subhead(Strings.codeEdit, tone: .primary)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, VSpace.xl)

            CodeBoxes(wrongAttempts: wrongAttempts, onComplete: onFinished)

            HStack(spacing: VSpace.xs) {
                if secondsLeft > 0 {
                    AppText.subhead(Strings.codeResendIn)
                    AppText(
                        verbatim: Duration.seconds(secondsLeft).formatted(
                            .time(pattern: .minuteSecond)
                        ),
                        role: .timer
                    )
                    .contentTransition(
                        reduceMotion ? .opacity : .numericText(countsDown: true)
                    )
                } else {
                    Button(action: resend) {
                        AppText.subhead(Strings.codeResend, tone: .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, VSpace.xl)

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
        .task(id: resends) {
            secondsLeft = Self.resendSeconds
            while secondsLeft > 0 {
                do { try await Task.sleep(for: .seconds(1)) } catch { return }
                withAnimation(
                    VMotion.resolved(VMotion.counter, reduce: reduceMotion)
                ) {
                    secondsLeft -= 1
                }
            }
        }.loadingIndicator(isLoading)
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
