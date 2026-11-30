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

enum AuthRoute: Hashable { case profileSetup }
enum HomeRoute: Hashable {
    case chat; case chatInfo;
    case settings; case themePage; case blockedUsers;
}

@Observable final class AppRouter {
    var phase: AppPhase = .splash
    var authPath: [AuthRoute] = []
    var homePath: [HomeRoute] = []
}
