//
//  SettingsList.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import SwiftUI
import VellutoKit

struct SettingsPage: View {
    @State private var notifications: Bool = true
    @State private var isSigningOut: Bool = false
    @State private var isDeleting: Bool = false
    @AppStorage(AppearanceKey.theme) private var theme: AppTheme = .automatic
    @Environment(AppRouter.self) private var router
    @Environment(AuthViewModel.self) private var auth
    @Environment(ChatViewModel.self) private var chats

    var body: some View {
        ScrollView {
            VStack(spacing: VSpace.m) {
                if let profile = chats.profile {
                    NavigationLink(value: HomeRoute.profile(profile)) {
                        ProfileCard(profile: profile)
                    }
                }

                SettingsGroup {
                    NavigationLink(value: HomeRoute.starred) {
                        SettingsRow(Strings.settingsStarred, icon: VImagePath.star)
                    }

                    SettingsRow(Strings.settingsNotifications, icon: VImagePath.bell) {
                        Toggle(isOn: $notifications) {
                            Text(Strings.settingsNotifications)
                        }
                        .labelsHidden()
                        .tint(.vAccent)
                        .vHaptic(VHaptic.onToggle, trigger: notifications)
                    }

                    NavigationLink(value: HomeRoute.themePage) {
                        SettingsRow(Strings.settingsAppearance, icon: VImagePath.appearance) {
                            AppText.message(theme.title, tone: .secondary)
                            Chevron()
                        }
                    }

                    NavigationLink(value: HomeRoute.blockedUsers) {
                        SettingsRow(Strings.settingsBlocked, icon: VImagePath.blocked) {
                            AppText(verbatim: "2", tone: .secondary)
                                .monospacedDigit()
                            Chevron()
                        }
                    }
                }

                SettingsGroup {
                    SettingsRow(Strings.settingsPrivacy, icon: VImagePath.lock)
                    SettingsRow(Strings.settingsTerms, icon: VImagePath.document)
                }

                SettingsGroup {
                    SettingsRow(Strings.settingsSupport, icon: VImagePath.support)
                    SettingsRow(Strings.settingsInvite, icon: VImagePath.invite)
                }

                SettingsGroup {
                    Button {
                        isSigningOut = true
                    } label: {
                        SettingsRow(Strings.settingsSignOut, icon: VImagePath.signOut){}
                    }
                    
                    Button {
                        isDeleting = true
                    } label: {
                        SettingsRow(Strings.settingsDelete,titleTone: .error, icon: VImagePath.delete){}
                    }
                }
            }
            .padding(.all, VSpace.m)
        }

        .buttonStyle(.plain)
        .background(alignment: .topLeading) {
            VAmbientGlow()
                .offset(x: -VSize.glowWidth / 4, y: -VSize.glowHeight / 4)
                .ignoresSafeArea(edges: .top)
        }
        .background(.vBackground)
        .navigationTitle(Text(Strings.tabSettings))
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if #available(iOS 26, *) {
                ToolbarItem(placement: .largeTitle) {
                    AppText.largeTitle(Strings.tabSettings)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 10)
                }
            }
        }
        .alert(Text(Strings.settingsSignOutTitle), isPresented: $isSigningOut) {
            Button(role: .cancel) {} label: {
                Text(Strings.cancel)
            }
            Button(role: .destructive, action: signOut) {
                Text(Strings.settingsSignOut)
            }
        } message: {
            Text(Strings.settingsSignOutMessage)
        }
        .alert(Text(Strings.settingsDeleteTitle), isPresented: $isDeleting) {
            Button(role: .cancel) {} label: {
                Text(Strings.cancel)
            }
            Button(role: .destructive, action: deleteAccount) {
                Text(Strings.settingsDelete)
            }
        } message: {
            Text(Strings.settingsDeleteMessage)
        }
        .loadingIndicator(auth.deleteAccountState.isLoading)
    }

    private func signOut() {
        Task {
            await auth.signOut()
            router.open(.signedOut)
        }
    }

    private func deleteAccount() {
        Task {
            await auth.deleteAccount()
            guard case .success = auth.deleteAccountState else { return }
            router.open(.signedOut)
        }
    }
}

private struct ProfileCard: View {
    let profile: Contact

    var body: some View {
        HStack(spacing: VSpace.m) {
            UserImage(title: profile.name, imageURL: profile.imageSource)

            VStack(alignment: .leading, spacing: VSpace.xs) {
                AppText(verbatim: profile.name, role: .storyCaption)
                if let about = profile.about {
                    AppText(verbatim: about, role: .subhead)
                }
            }

            Spacer()

            Chevron()
        }
        .padding(.horizontal, VSpace.m)
        .padding(.vertical, VSpace.s)
        .background(.vSurface, in: .rect(cornerRadius: VRadius.group, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

struct SettingsGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(rows) { row in
                    row

                    if row.id != rows.last?.id {
                        Rectangle()
                            .fill(.vHairline)
                            .frame(height: VSize.outline)
                            .padding(.leading, VSpace.m + VSize.tile + VSpace.xm)
                    }
                }
            }
        }
        .background(.vSurface, in: .rect(cornerRadius: VRadius.group, style: .continuous))
    }
}

struct SettingsRow<Trailing: View>: View {
    let title: LocalizedStringResource
    let titleTone: TextTone?
    let icon: String
    let trailing: Trailing

    init(_ title: LocalizedStringResource,titleTone: TextTone? = nil, icon: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.titleTone = titleTone
        self.icon = icon
        self.trailing = trailing()
    }

    var body: some View {
        HStack(spacing: VSpace.xm) {
            Image(systemName: icon)
                .font(.footnote)
                .foregroundStyle(.vTextPrimary)
                .frame(width: VSize.tile, height: VSize.tile)
                .background(.vRaised, in: .rect(cornerRadius: VRadius.tile, style: .continuous))
                .accessibilityHidden(true)

            AppText.message(title, tone: titleTone)

            Spacer()

            trailing
        }
        .padding(.horizontal, VSpace.m)
        .frame(minHeight: VSize.xxl)
        .contentShape(.rect)
    }
}

extension SettingsRow where Trailing == Chevron {
    init(_ title: LocalizedStringResource, icon: String) {
        self.init(title, icon: icon) { Chevron() }
    }
}

struct Chevron: View {
    var body: some View {
        Image(systemName: VImagePath.rightArrow)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.vTextSecondary)
            .accessibilityHidden(true)
    }
}

#Preview("Obsidian") {
        SettingsPage()
            .environment(AppRouter())
            .environment(AppContainer().auth)
            .environment(AppContainer().chat)
            .preferredColorScheme(.dark)

  
}

#Preview("Pearl") {
        SettingsPage()
            .environment(AppRouter())
            .environment(AppContainer().auth)
            .environment(AppContainer().chat)
            .preferredColorScheme(.light)

    
}
