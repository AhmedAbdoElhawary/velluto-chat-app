//
//  AppErrorMapper.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation
import OSLog
import Supabase


extension AppError {
    init(_ error: any Error) {
        switch error {
        case let error as AppError: self = error
        case is CancellationError: self = .cancelled
        case let error as URLError: self = AppError(url: error)
        case let error as AuthError: self = AppError(auth: error)
        case let error as PostgrestError: self = AppError(postgrest: error)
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
        case .overRequestRateLimit, .overEmailSendRateLimit: self = .rateLimited
        case .sessionNotFound, .refreshTokenNotFound: self = .sessionExpired
        default: self = .unknown
        }
    }

    private init(postgrest error: PostgrestError) {
        switch error.code {
        case "23505": self = .alreadyExists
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
        if appError == .unknown { logger.error("This is unknowing error and not able to map it: \n\(String(describing: error))") }
        throw appError
    }
}
