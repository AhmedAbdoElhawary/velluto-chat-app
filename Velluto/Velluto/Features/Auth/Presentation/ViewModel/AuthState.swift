//
//  AuthState.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

enum AuthState<S, F> {
    case initial
    case loading
    case success(value: S)
    case failed(reason: F)
}
