//
//  CreateProfileUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//


import Foundation

struct CreateProfileUseCase {
    let auth: AuthRepositoryProtocol

    func callback(profile: UserProfileSetup) async throws(AppError) {
        guard profile.isValid else { throw .custom(error: Strings.errorInvalidInput) }
        try await auth.saveProfile(profile: profile)
    }
}
