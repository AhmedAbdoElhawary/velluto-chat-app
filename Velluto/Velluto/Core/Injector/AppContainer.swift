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

    let emailValid: AuthViewModel = AuthViewModel(
        emailValidation: EmailValidationUseCase(
            auth: AuthRepositoryImpl(client: client)
        ),
        emailCodeValidation: EmailCodeValidationUseCase(
            auth: AuthRepositoryImpl(client: client)
        )
    )

}
