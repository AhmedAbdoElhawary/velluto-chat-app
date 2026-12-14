//
//  CreateProfileUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//


import Foundation

struct CreateProfileUseCase {
    let auth: AuthRepositoryProtocol

    func callback(profile: UserProfileSetup) async throws(AppError) -> AccountStatus {
        let about = profile.about?.trimmingCharacters(in: .whitespacesAndNewlines)
        let profile = UserProfileSetup(
            image: profile.image,
            name: profile.name.trimmingCharacters(in: .whitespacesAndNewlines),
            username: profile.username,
            about: about?.isEmpty == true ? nil : about
        )
        guard profile.isValid else { throw .custom(error: Strings.errorInvalidInput) }
        try await auth.saveProfile(profile: profile)
        return .needsPassword
    }
}
