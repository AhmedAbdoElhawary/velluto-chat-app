//
//  CodeForm.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct CodeForm: View {
    let email: String
    let wrongAttempts: Int
    let onComplete: (String) -> Void
    let onResend: () async -> Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var resends = 0
    @State private var secondsLeft = Self.resendSeconds

    private static let resendSeconds = 60

    private func resend() {
        Task {
            if await onResend() { resends += 1 }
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

            CodeBoxes(wrongAttempts: wrongAttempts, onComplete: onComplete)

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
        }
    }
}

#Preview("Obsidian") {
    CodeForm(email: "sofia@conti.studio", wrongAttempts: 0, onComplete: { _ in }, onResend: { true })
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    CodeForm(email: "sofia@conti.studio", wrongAttempts: 0, onComplete: { _ in }, onResend: { true })
        .preferredColorScheme(.light)
}
