//
//  AppErrorMapper.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation
import OSLog
import Supabase


// this file mostly create with claude as it give me the most errors that happend with supabase
extension AppError {
    init(_ error: any Error) {
        switch error {
        case let error as AppError: self = error
        case is CancellationError: self = .cancelled
        case let error as URLError: self = AppError(url: error)
        case let error as AuthError: self = AppError(auth: error)
        case let error as PostgrestError: self = AppError(postgrest: error)
        case let error as StorageError: self = AppError(storage: error)
        case let error as FunctionsError: self = AppError(functions: error)
        default: self = .unknown
        }
    }

    private init(url error: URLError) {
        switch error.code {
        case .cancelled: self = .cancelled
        case .notConnectedToInternet, .networkConnectionLost, .timedOut,
             .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed, .dataNotAllowed:
            self = .offline
        default: self = .unknown
        }
    }

    private init(auth error: AuthError) {
        switch error.errorCode {
        case .otpExpired: self = .invalidCode
        case .invalidCredentials: self = .invalidCredentials
        case .weakPassword: self = .weakPassword
        case .samePassword: self = .samePassword
        case .emailExists, .userAlreadyExists: self = .alreadyExists
        case .validationFailed: self = .invalidEmail
         case .otpDisabled, .userNotFound: self = .notFound
        case .emailNotConfirmed: self = .notConfirmed
        case .overRequestRateLimit, .overEmailSendRateLimit: self = .rateLimited
        case .sessionNotFound, .sessionExpired, .refreshTokenNotFound, .refreshTokenAlreadyUsed,
             .badJWT, .invalidJWT, .reauthenticationNeeded, .reauthenticationNotValid:
            self = .sessionExpired
        default: self = .unknown
        }
    }

    private init(postgrest error: PostgrestError) {
        switch error.code {
        case "23505": self = .alreadyExists
        case "23514": self = .invalidInput
        // .single() found no row
        case "PGRST116": self = .notFound
        case "PGRST301", "PGRST303": self = .sessionExpired
        default: self = .unknown
        }
    }

    /// the sign-in function passes the auth server's status codes through
    private init(functions error: FunctionsError) {
        switch error {
        case .httpError(code: 400, _): self = .invalidCredentials
        case .httpError(code: 429, _): self = .rateLimited
        default: self = .unknown
        }
    }

    private init(storage error: StorageError) {
        switch error.statusCode {
        case "413": self = .tooLarge
        default: self = .unknown
        }
    }
}

private let logger = Logger(subsystem: "com.ahmedelhawary.velluto", category: "data")

func withAppError<T>(_ work:@escaping () async throws -> T) async throws(AppError) -> T {
    do {
        return try await work()
    } catch {
        let appError = AppError(error)
        logger.error("This is unknowing error and not able to map it: \n\(String(describing: error))")
        throw appError
    }
}
