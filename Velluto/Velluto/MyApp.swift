import SwiftUI
import VellutoKit

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(AppearanceKey.theme) private var theme: AppTheme = .automatic
    @State private var router = AppRouter()
    private static let container = AppContainer()
    @State private var auth = Self.container.auth
    @State private var chat = Self.container.chat
    @State private var blocks = Self.container.blocks

    var body: some View {
        ZStack {
            Color.vBackground.ignoresSafeArea()

            switch router.phase {
            case .splash:
                SplashView()
                    .task {
                        async let status = auth.launchStatus()
                        try? await Task.sleep(for: .seconds(VMotion.launchHold))
                        let next = await status
                        withAnimation(
                            reduceMotion
                                ? .easeInOut(
                                    duration: VMotion.launchReducedFade
                                )
                                : VMotion.launch
                        ) {
                            router.open(next)
                        }
                    }
                    .transition(
                        reduceMotion
                            ? .opacity
                            : .opacity.combined(
                                with: .scale(scale: VMotion.launchScale)
                            )
                    )
                    .zIndex(1)

            case .onBoadring:
                OnBoarding()
                    .transition(
                        reduceMotion
                            ? .identity : .offset(y: VMotion.launchRise)
                    )

            case .auth:
                NavigationStack(path: $router.authPath) {
                    CreateAccountPage()
                        .navigationDestination(for: AuthRoute.self) { route in
                            switch route {
                            case .code(let email, let flow):
                                CodePage(email: email, flow: flow)
                            case .profileSetup:
                                ProfileSetupPage()
                            case .password(let flow):
                                PasswordPage(flow: flow)
                            case .signIn:
                                SignInPage()
                            case .forgotPassword(let noPassword):
                                ForgotPasswordPage(noPassword: noPassword)
                            }
                        }
                }
                .tint(.vAccent)
                .transition(
                    reduceMotion ? .identity : .offset(y: VMotion.launchRise)
                )
                /// a later sign-out would reopen the stack on profile setup
                .onDisappear { router.authPath = [] }

            case .main:
                NavigationStack(path: $router.homePath) {
                    HomePage()
                        .navigationDestination(for: HomeRoute.self) { route in
                            let profileC = Self.container.profile()
                            
                            switch route {
                            case .chat(let target, let messageID):
                                ChatPage(
                                    vm: Self.container.conversation(target, startID: messageID)
                                )
                            case .contactInfo(let contact, let chat):
                                ContactInfoPage(contact: contact, chat: chat)
                            case .groupInfo(let chat):
                                GroupInfoPage(vm: Self.container.groupInfo(chat))
                            case .settings:
                                SettingsPage()
                            case .profile(let profile):
                                ProfilePage(profile: profile, vm:profileC)
                            case .username:
                                UsernamePage(vm: profileC)
                            case .email:
                                EmailPage(vm: profileC)
                            case .emailCode(let newEmail):
                                EmailCodePage(newEmail: newEmail, vm: Self.container.profile())
                            case .password:
                                ChangePasswordPage(vm: profileC)
                            case .deleteAccount:
                                DeleteAccountPage(vm: profileC)
                            case .themePage:
                                ThemePage()
                            case .blockedUsers:
                                BlockedUsersPage()
                            case .starred:
                                StarredPage(vm: Self.container.starred())
                            }
                        }
                }
                .environment(chat)
                .environment(blocks)
                /// the next account must not open on this one's chats
                .onDisappear {
                    chat.reset()
                    blocks.reset()
                }
                .task { await blocks.load() }
                .task {
                    await chat.loadChats()
                    await chat.listenToChats()
                }
                .tint(.vAccent)
                .transition(
                    reduceMotion ? .identity : .offset(y: VMotion.launchRise)
                )
            }
        }
        .environment(router)
        .environment(auth)
        .toast($auth.toast)
        /// a session can die on its own (revoked, account deleted on another phone)
        .task {
            for await _ in auth.signedOutEvents() where router.phase == .main {
                router.open(.signedOut)
            }
        }
        .preferredColorScheme(theme.scheme)
    }
}
#Preview("Obsidian") {
    RootView()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    RootView()
        .preferredColorScheme(.light)
}
