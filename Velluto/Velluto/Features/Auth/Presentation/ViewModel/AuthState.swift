//
//  AuthState.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

enum AuthState<S> {
    case initial
    case loading
    case success(value: S)
    case failed(reason: AppError)
}

extension AuthState {
    var isLoading: Bool {
        if case .loading = self { true } else { false }
    }
}
