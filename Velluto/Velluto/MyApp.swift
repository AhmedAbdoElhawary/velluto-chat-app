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
    @State private var router = AppRouter()
    @State private var auth = AppContainer().emailValid
    
    var body: some View {
        ZStack {
            Color.vBackground.ignoresSafeArea()

            switch router.phase {
            case .splash:
                SplashView {
                    withAnimation(
                        reduceMotion
                            ? .easeInOut(duration: VMotion.launchReducedFade)
                            : VMotion.launch
                    ) {
                        router.phase = .onBoadring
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
                            case .forgotPassword:
                                ForgotPasswordPage()
                            }
                        }
                }
                .environment(auth)
                .toast($auth.toast)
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

                            switch route {
                            case .chat:
                                ChatPage()
                            case .chatInfo:
                                ChatInfoPage()
                            case .settings:
                                SettingsPage()
                            case .themePage:
                                ThemePage()
                            case .blockedUsers:
                                BlockedUsersPage()
                            }
                        }
                }
                .tint(.vAccent)
                .transition(
                    reduceMotion ? .identity : .offset(y: VMotion.launchRise)
                )
            }
        }
        .environment(router)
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
