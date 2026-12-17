//
//  DeleteAccountPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

import SwiftUI
import VellutoKit

struct DeleteAccountPage: View {
    @State var vm: ProfileViewModel
    @State private var password = ""
    @State private var isConfirming = false
    @FocusState private var isFocused: Bool

    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.s) {
            AppText.subhead(Strings.settingsDeletePassword, lineLimit: nil)
                .padding(.horizontal, VSpace.m)

            FieldCard {
                PasswordField(
                    text: $password,
                    isFocused: $isFocused,
                    isNew: false,
                    prompt: Strings.passwordCurrent
                )
                .submitLabel(.done)
                .onSubmit(check)
            }

            ForgotPasswordButton()

            Spacer()

            PrimaryButton(label: Strings.settingsDelete, enable: !password.isEmpty, onTap: check)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.all, VSpace.m)
        .background(.vBackground)
        .navigationTitle(Text(Strings.settingsDelete))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.settingsDelete)
            }
        }
        .alert(Text(Strings.settingsDeleteTitle), isPresented: $isConfirming) {
            Button(role: .cancel) {} label: {
                Text(Strings.cancel)
            }
            Button(role: .destructive, action: deleteAccount) {
                Text(Strings.messageDelete)
            }
        } message: {
            Text(Strings.settingsDeleteMessage)
        }
        .toast($vm.toast)
        .loadingIndicator(vm.isLoading || auth.deleteAccountState.isLoading)
        .onAppear { isFocused = true }
    }

    private func check() {
        guard !password.isEmpty else { return }
        Task { isConfirming = await vm.checkPassword(password) }
    }

    private func deleteAccount() {
        Task {
            /// the server wants a password from the last 5 minutes, the pop-up may be open longer
            guard await vm.checkPassword(password) else { return }
            await auth.deleteAccount()
            guard case .success = auth.deleteAccountState else { return }
            router.open(.signedOut)
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        DeleteAccountPage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        DeleteAccountPage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .preferredColorScheme(.light)
}
