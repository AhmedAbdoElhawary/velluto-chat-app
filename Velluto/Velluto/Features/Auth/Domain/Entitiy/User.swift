//
//  User.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation

enum AccountStatus { case initailOnBoarding, signedOut, needsProfile, needsPassword, ready }
enum CodeFlow: Hashable { case signUp, reset }

struct UserProfileSetup {
    let image: Data?
    let name: String
    let username: String
    let about: String?
    
    var isValid: Bool {
        username.isUsernameValid && !name.isEmpty
    }
}

