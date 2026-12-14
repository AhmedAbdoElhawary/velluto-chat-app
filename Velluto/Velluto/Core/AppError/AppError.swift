//
//  AppError.swift
//  VellutoDomain
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation

public enum AppError: Error, Equatable {
    case offline
    case rateLimited
    case sessionExpired
    case cancelled
    case unknown

    case invalidEmail
    case invalidCode
    case invalidCredentials
    case noPassword
    case weakPassword
    case samePassword
    case alreadyExists
    case notFound
    case notConfirmed
    case invalidInput
    case tooLarge
    case custom(error: LocalizedStringResource)
}
