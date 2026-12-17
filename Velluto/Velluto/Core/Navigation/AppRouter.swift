//
//  AppRouter.swift
//  Velluto
//
//  Created by ahmed elhawary on 25/11/2026.
//

import Observation

enum AppPhase {
    case splash, onBoadring, auth, main
}

enum PasswordFlow: Hashable {
    case create
    case reset(email: String)
}

enum AuthRoute: Hashable {
    case code(email: String, flow: CodeFlow)
    case profileSetup, signIn
    case forgotPassword(noPassword: Bool)
    case password(PasswordFlow)
}
enum HomeRoute: Hashable {
    case chat(chat: ChatTarget, messageID: Message.ID? = nil); case contactInfo(Contact, chat: Chat? = nil); case groupInfo(Chat);
    case settings; case themePage; case blockedUsers; case starred;
    case profile(Contact); case username; case email; case emailCode(newEmail: String); case password;
    case deleteAccount
}

@Observable final class AppRouter {
    var phase: AppPhase = .splash
    var authPath: [AuthRoute] = []
    var homePath: [HomeRoute] = []

    func open(_ status: AccountStatus) {
        switch status {
        case .initailOnBoarding:
            homePath = []
            phase = .onBoadring
        case .signedOut:
            homePath = []
            authPath = []
            phase = .auth
        case .needsProfile:
            authPath = [.profileSetup]
            phase = .auth
        case .needsPassword:
            authPath = [.password(.create)]
            phase = .auth
        case .ready:
            phase = .main
        }
    }
}
