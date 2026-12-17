//
//  BlockRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

class BlockRepositoryImpl: BlockRepositoryProtocol {
    private let data: BlockDataSource
    init(data: BlockDataSource) { self.data = data }

    func blockedUsers() async throws(AppError) -> [Contact] {
        try await withAppError { try await self.data.blockedUsers().map(\.contact) }
    }

    func block(id: Contact.ID) async throws(AppError) {
        try await withAppError { try await self.data.block(userId: id) }
    }

    func unblock(id: Contact.ID) async throws(AppError) {
        try await withAppError { try await self.data.unblock(userId: id) }
    }

    func report(id: Contact.ID) async throws(AppError) {
        try await withAppError { try await self.data.report(userId: id) }
    }
}
