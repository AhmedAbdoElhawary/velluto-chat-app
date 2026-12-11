//
//  AppError.swift
//  VellutoDomain
//
//  Created by ahmed elhawary on 11/12/2026.
//

public enum AppError: Error {
    case offline
    case rateLimited
    case sessionExpired
    case cancelled
    case unknown

    case invalidEmail
    case invalidCode
    case invalidCredentials
    case weakPassword
    case samePassword
    case alreadyExists
    case notFound
    case notConfirmed
    case invalidInput
    case tooLarge
}
