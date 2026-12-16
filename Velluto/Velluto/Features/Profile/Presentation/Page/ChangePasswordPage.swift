//
//  ChangePasswordPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct ChangePasswordPage: View {
    @State var vm: ProfileViewModel
    @State private var current = ""
    @State private var new = ""
    @State private var isSaved = false
    @State private var isForgotten = false
    @FocusState private var isCurrentFocused: Bool
    @FocusState private var isNewFocused: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth

    private var isValid: Bool { !current.isEmpty && auth.validatedPassword(password: new) }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.s) {
            FieldCard {
                PasswordField(
                    text: $current,
                    isFocused: $isCurrentFocused,
                    isNew: false,
                    prompt: Strings.passwordCurrent
                )
                .submitLabel(.next)
                .onSubmit { isNewFocused = true }
            }

            Button {
                isForgotten = true
            } label: {
                AppText.footnote(Strings.welcomeBackForgot, tone: .primary)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, VSpace.m)
            .padding(.bottom, VSpace.s)

            FieldCard {
                PasswordField(
                    text: $new,
                    isFocused: $isNewFocused,
                    isNew: true,
                    prompt: Strings.passwordNewTitle
                )
                .submitLabel(.done)
                .onSubmit(save)
            }

            AppText.caption(Strings.passwordFooter, lineLimit: nil)
                .padding(.horizontal, VSpace.m)

            Spacer()

            PrimaryButton(label: Strings.save, enable: isValid, onTap: save)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.all, VSpace.m)
        .background(.vBackground)
        .navigationTitle(Text(Strings.fieldPassword))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.fieldPassword)
            }
        }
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
        .toast($vm.toast)
        .loadingIndicator(vm.isLoading)
        .vHaptic(VHaptic.onPasswordSaved, trigger: isSaved)
        .onAppear { isCurrentFocused = true }
    }

    private func save() {
        guard isValid else { return }
        Task {
            guard await vm.changePassword(current: current, new: new) else { return }
            isSaved = true
            dismiss()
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
    NavigationStack {
        ChangePasswordPage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        ChangePasswordPage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.light)
}
