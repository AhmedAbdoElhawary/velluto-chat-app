//
//  CreateAccountPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//

import SwiftUI
import VellutoDomain
import VellutoKit

struct CreateAccountPage: View {
    @Environment(AppRouter.self) private var router
    @State private var email: String = ""
    @FocusState private var isFocused: Bool
    private var isValid: Bool { Email.isValid(email) }

    var body: some View {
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

            PrimaryButton(label: Strings.continueText, enable: isValid, onTap: next)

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
    }

    private func next() {
        guard isValid else { return }
        router.authPath.append(.code(email: email, flow: .signUp))
    }
}

#Preview("Obsidian") {
    NavigationStack {
        CreateAccountPage()
    }
    .environment(AppRouter())
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        CreateAccountPage()
    }
    .environment(AppRouter())
    .preferredColorScheme(.light)
}
