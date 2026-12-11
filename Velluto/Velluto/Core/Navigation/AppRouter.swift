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

enum CodeFlow: Hashable { case signUp, reset }
enum PasswordFlow: Hashable {
    case create
    case reset(email: String)
}

enum AuthRoute: Hashable {
    case code(email: String, flow: CodeFlow)
    case profileSetup, signIn, forgotPassword
    case password(PasswordFlow)
}
enum HomeRoute: Hashable {
    case chat; case chatInfo;
    case settings; case themePage; case blockedUsers;
}

@Observable final class AppRouter {
    var phase: AppPhase = .splash
    var authPath: [AuthRoute] = []
    var homePath: [HomeRoute] = []
}
