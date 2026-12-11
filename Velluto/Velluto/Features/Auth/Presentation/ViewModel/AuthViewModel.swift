//
//  AuthState.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

final class AuthState{
    let auth: AuthRepositoryProtocol
    
    init(auth: AuthRepositoryProtocol) {
        self.auth = auth
    }
    
    func validateEmail(email: String){
        
    }
}
