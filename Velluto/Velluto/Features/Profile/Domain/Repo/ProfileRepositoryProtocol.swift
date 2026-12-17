//
//  ProfileRepositoryProtocol.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import Foundation

protocol ProfileRepositoryProtocol: Sendable {
    var email: String { get }
    func update(
        name: String,
        about: String?,
        photo: Data?,
        oldPhoto: URL?
    ) async throws(AppError) -> Contact
    func update(username: String) async throws(AppError) -> Contact
    func changeEmail(to email: String) async throws(AppError)
    func verifyEmailChange(email: String, code: String) async throws(AppError)
    func checkPassword(_ password: String) async throws(AppError)
    func changePassword(to password: String) async throws(AppError)
}
