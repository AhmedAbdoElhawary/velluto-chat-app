//
//  EmailPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct EmailPage: View {
    @State var vm: ProfileViewModel
    @State private var email = ""
    @FocusState private var isFocused: Bool

    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth

    private var isValid: Bool {
        auth.validateEmail(email: email)
            && email.trimmingCharacters(in: .whitespaces).lowercased() != vm.email
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.s) {
            AppText.caption(Strings.emailCurrent)
                .textCase(.uppercase)
                .padding(.horizontal, VSpace.m)

            FieldCard {
                AppText(verbatim: vm.email, tone: .secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.bottom, VSpace.s)

            FieldCard {
                EmailField(text: $email, prompt: Strings.emailNew)
                    .focused($isFocused)
                    .submitLabel(.continue)
                    .onSubmit(next)
            }

            AppText.caption(Strings.emailFooter, lineLimit: nil)
                .padding(.horizontal, VSpace.m)

            Spacer()

            PrimaryButton(label: Strings.continueText, enable: isValid, onTap: next)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.all, VSpace.m)
        .background(.vBackground)
        .navigationTitle(Text(Strings.fieldEmail))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.fieldEmail)
            }
        }
        .toast($vm.toast)
        .loadingIndicator(vm.isLoading)
        .onAppear { isFocused = true }
    }

    private func next() {
        guard isValid else { return }
        Task {
            guard let email = await vm.changeEmail(to: email) else { return }
            router.homePath.append(.emailCode(newEmail: email))
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        EmailPage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        EmailPage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.light)
}
