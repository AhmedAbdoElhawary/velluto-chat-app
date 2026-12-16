//
//  UsernamePage.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct UsernamePage: View {
    @State var vm: ProfileViewModel
    @State private var username = ""
    @FocusState private var isFocused: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(AuthViewModel.self) private var auth
    @Environment(ChatViewModel.self) private var chats

    private var isChanged: Bool { username != chats.profile?.username }

    private var canSave: Bool {
        if case .success(true) = auth.usernameState { isChanged } else { false }
    }

    private var error: LocalizedStringResource? {
        if case .failed(let reason) = auth.usernameState { reason.message } else { nil }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpace.s) {
                FieldCard {
                    HStack(spacing: 0) {
                        AppText(verbatim: "@")
                        TextField(
                            text: $username,
                            prompt: Text(Strings.profileUsername, role: .subhead)
                        ) {
                            Text(Strings.profileUsernameTitle)
                        }
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .tint(.vAccent)
                        .focused($isFocused)
                        .submitLabel(.done)
                        .onSubmit(save)

                        if auth.usernameState.isLoading {
                            ProgressView()
                        } else if canSave {
                            Image(systemName: VImagePath.checkCircle)
                                .foregroundStyle(.vAccent)
                                .accessibilityLabel(Text(Strings.usernameAvailable))
                        }
                    }
                }

                AppText.caption(
                    error ?? Strings.usernameFooter,
                    tone: error == nil ? nil : .error,
                    lineLimit: nil
                )
                .padding(.horizontal, VSpace.m)
            }
            .padding(.all, VSpace.m)
        }
        .background(.vBackground)
        .navigationTitle(Text(Strings.profileUsernameTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.profileUsernameTitle)
            }
            ToolbarItem(placement: .confirmationAction) {
                BarButton(label: Strings.save, enable: canSave, onTap: save)
            }
        }
        .toast($vm.toast)
        .loadingIndicator(vm.isLoading)
        .onAppear {
            username = chats.profile?.username ?? ""
            isFocused = true
        }
        .task(id: username) { await auth.checkUsername(isChanged ? username : "") }
    }

    private func save() {
        guard canSave else { return }
        Task {
            guard let profile = await vm.edit(username: username) else { return }
            chats.profile = profile
            dismiss()
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        UsernamePage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        UsernamePage(vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.light)
}
