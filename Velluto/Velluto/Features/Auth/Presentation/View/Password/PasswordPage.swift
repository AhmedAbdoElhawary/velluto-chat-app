//
//  PasswordPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//

import SwiftUI
import VellutoDomain
import VellutoKit

struct PasswordPage: View {
    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var password: String = ""
    @State private var isSaved = false
    @FocusState private var isFocused: Bool
    let flow: PasswordFlow
    private var isValid: Bool { if case .success = auth.createPasswordState{true} else {false} }

    private var title: LocalizedStringResource {
        switch flow {
        case .create: Strings.passwordCreateTitle
        case .reset: Strings.passwordNewTitle
        }
    }

    private var subtitle: LocalizedStringResource {
        switch flow {
        case .create: Strings.passwordCreateSubtitle
        case .reset(let email): Strings.passwordNewSubtitle(email)
        }
    }

    private var buttonLabel: LocalizedStringResource {
        switch flow {
        case .create: Strings.done
        case .reset: Strings.save
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xm) {
            AppText.display(title, lineLimit: nil)

            AppText.subhead(subtitle, lineLimit: nil)
                .padding(.bottom, VSpace.m)

            FieldCard {
                PasswordField(text: $password, isFocused: $isFocused, isNew: true)
                    .submitLabel(.done)
                    .onSubmit(save)
            }

            AppText.caption(Strings.passwordFooter, lineLimit: nil)
                .padding(.horizontal, VSpace.m)

            Spacer()

            PrimaryButton(label: buttonLabel, enable: isValid, onTap: save)

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
        .vHaptic(VHaptic.onPasswordSaved, trigger: isSaved)
        .onAppear { isFocused = true }
    }

    private func save() {
        Task{
            await auth.createPassword(password)
            
            guard isValid else { return }
            isSaved = true
            withAnimation(
                reduceMotion
                    ? .easeInOut(duration: VMotion.launchReducedFade)
                    : VMotion.launch
            ) {
                router.phase = .main
            }
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        PasswordPage(flow: .create)
    }
    .environment(AppRouter())
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        PasswordPage(flow: .create)
    }
    .environment(AppRouter())
    .preferredColorScheme(.light)
}

#Preview("New password") {
    NavigationStack {
        PasswordPage(flow: .reset(email: "sofia@conti.studio"))
    }
    .environment(AppRouter())
    .preferredColorScheme(.dark)
}
