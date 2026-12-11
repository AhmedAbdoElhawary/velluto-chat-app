//
//  User.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

struct UserProfileSetup {
    let image: String
    let name: String
    let username: String
    let about: String?

}

struct User {
    let profile: UserProfileSetup
    let password: String
}
