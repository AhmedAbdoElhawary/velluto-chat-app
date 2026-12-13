//
//  AppContainer.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation
import Supabase

final class AppContainer {
    static let client = SupabaseClient(
        supabaseURL: URL(
            string:
                "https://\(Bundle.main.object(forInfoDictionaryKey: "SupabaseHost") as! String)"
        )!,
        supabaseKey: Bundle.main.object(forInfoDictionaryKey: "SupabaseKey")
            as! String
    )

    let emailValid: AuthViewModel

    init() {
        let repo = AuthRepositoryImpl(data: AuthDataSource(client: Self.client))
        emailValid = AuthViewModel(
            emailValidation: EmailValidationUseCase(auth: repo),
            emailCodeValidation: EmailCodeValidationUseCase(auth: repo),
            usernameUseCase: UsernameAvailableUseCase(auth: repo),
            createProfileUseCase: CreateProfileUseCase(auth: repo),
            createPasswordUseCase: CreatePasswordUseCase(auth: repo),
        )
    }

}
