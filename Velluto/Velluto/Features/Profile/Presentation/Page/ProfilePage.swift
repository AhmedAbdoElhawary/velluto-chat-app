//
//  ProfilePage.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct ProfilePage: View {
    @State var vm: ProfileViewModel
    @State private var name: String
    @State private var about: String
    @State private var photo: Data?
    private let profile: Contact

    @Environment(\.dismiss) private var dismiss
    @Environment(ChatViewModel.self) private var chats

    init(profile: Contact, vm: ProfileViewModel) {
        self.profile = profile
        _vm = State(initialValue: vm)
        _name = State(initialValue: profile.name)
        _about = State(initialValue: profile.about ?? "")
    }

    private var canSave: Bool {
        !name.isBlank && (name != profile.name || about != profile.about ?? "" || photo != nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpace.m) {
                AvatarPicker(
                    data: $photo,
                    label: Strings.profilePhoto,
                    imageURL: profile.imageSource
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, VSpace.s)

                VStack(alignment: .leading, spacing: VSpace.s) {
                    FieldCard {
                        TextField(
                            text: $name,
                            prompt: Text(Strings.profileName, role: .subhead)
                        ) {
                            Text(Strings.profileName)
                        }
                        .textContentType(.name)

                        TextField(
                            text: $about,
                            prompt: Text(Strings.profileAbout, role: .subhead)
                        ) {
                            Text(Strings.profileAbout)
                        }
                    }
                    .tint(.vAccent)
                    .submitLabel(.done)

                    AppText.caption(Strings.profileFooter, lineLimit: nil)
                        .padding(.horizontal, VSpace.m)
                }

                SettingsGroup {
                    NavigationLink(value: HomeRoute.username) {
                        SettingsRow(Strings.profileUsernameTitle, icon: VImagePath.at) {
                            /// read from chats, it changes while this page is still open
                            AppText(
                                verbatim: "@\(chats.profile?.username ?? profile.username)",
                                tone: .secondary
                            )
                            Chevron()
                        }
                    }

                    NavigationLink(value: HomeRoute.email) {
                        SettingsRow(Strings.fieldEmail, icon: VImagePath.mail) {
                            AppText(verbatim: vm.email, tone: .secondary)
                            Chevron()
                        }
                    }

                    NavigationLink(value: HomeRoute.password) {
                        SettingsRow(Strings.fieldPassword, icon: VImagePath.lock)
                    }
                }
            }
            .padding(.all, VSpace.m)
        }
        .buttonStyle(.plain)
        .background(.vBackground)
        .navigationTitle(Text(Strings.profileTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.profileTitle)
            }
            ToolbarItem(placement: .confirmationAction) {
                BarButton(label: Strings.save, enable: canSave, onTap: save)
            }
        }
        .toast($vm.toast)
        .loadingIndicator(vm.isLoading)
        .onAppear { vm.loadEmail() }
    }

    private func save() {
        Task {
            guard
                let profile = await vm.edit(
                    name: name,
                    about: about,
                    photo: photo,
                    oldPhoto: profile.avatarPath
                )
            else { return }
            chats.profile = profile
            dismiss()
        }
    }
}

#Preview("Obsidian") {
    NavigationStack {
        ProfilePage(profile: ConversationRoom.mock.contacts[0], vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        ProfilePage(profile: ConversationRoom.mock.contacts[0], vm: AppContainer().profile())
    }
    .environment(AppRouter())
    .environment(AppContainer().auth)
    .environment(AppContainer().chat)
    .preferredColorScheme(.light)
}
