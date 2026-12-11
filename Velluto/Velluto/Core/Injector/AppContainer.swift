//
//  AppContainer.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

final class AppContainer {
    let auth: AuthRepositoryProtocol = AuthRepositoryImpl(client: SupabaseClient)
    let emailValidUseCase: AuthViewModel = AuthViewModel(emailValidation: EmailValidationUseCase(auth: auth))
}
