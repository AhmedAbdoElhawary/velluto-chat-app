//
//  BlockViewModel.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

import Observation

@Observable
final class BlockViewModel {
    private let blocks: BlockRepositoryProtocol
    init(blocks: BlockRepositoryProtocol) { self.blocks = blocks }

    var users: [Contact] = []
    var isLoading = false
    var isReported = false
    var toast: AppError?

    func isBlocked(_ contact: Contact) -> Bool {
        users.contains { $0.id == contact.id }
    }

    func load() async {
        if let users = try? await blocks.blockedUsers() { self.users = users }
    }

    func reset() { users = [] }

    func block(_ contact: Contact) async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await blocks.block(id: contact.id)
            if !isBlocked(contact) { users.insert(contact, at: 0) }
        } catch {
            toast = error
        }
    }

    func unblock(_ contact: Contact) async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await blocks.unblock(id: contact.id)
            users.removeAll { $0.id == contact.id }
        } catch {
            toast = error
        }
    }

    func report(_ contact: Contact, andBlock: Bool) async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await blocks.report(id: contact.id)
            if andBlock { await block(contact) }
            isReported = true
        } catch {
            toast = error
        }
    }
}
