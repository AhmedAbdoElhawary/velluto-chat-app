//
//  AppErrorTextHandler.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation

@MainActor
extension AppError {
    var message: LocalizedStringResource? {
        switch self {
        case .cancelled, .sessionExpired: nil
        case .offline: Strings.errorOffline
        case .rateLimited: Strings.errorRateLimited
        case .unknown: Strings.errorUnknown
        case .invalidEmail: Strings.errorInvalidEmail
        case .invalidCode: Strings.errorInvalidCode
        case .invalidCredentials: Strings.errorInvalidCredentials
        case .noPassword: Strings.forgotNoPasswordSubtitle
        case .weakPassword: Strings.errorWeakPassword
        case .samePassword: Strings.errorSamePassword
        case .alreadyExists: Strings.errorAlreadyExists
        case .notFound: Strings.errorNotFound
        case .notConfirmed: Strings.errorNotConfirmed
        case .invalidInput: Strings.errorInvalidInput
        case .tooLarge: Strings.errorTooLarge
        case .custom(let error): error
        }
    }
}
