//
//  User.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation

enum AccountStatus { case signedOut, needsProfile, needsPassword, ready }

struct UserProfileSetup {
    let image: Data?
    let name: String
    let username: String
    let about: String?
}

struct User {
    let profile: UserProfileSetup
    let password: String
}

