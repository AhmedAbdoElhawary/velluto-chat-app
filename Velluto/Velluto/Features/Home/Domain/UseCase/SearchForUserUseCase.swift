//
//  SearchUseCase.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Foundation

struct SearchForUserUseCase {
    let chat: ChatRepositoryProtocol

    func callback(page: Int, text: String) async throws(AppError) -> [Contact] {
        let query = text.usernameLowercasedNormalized
        let pattern = query.replacingOccurrences(of: "_", with: "\\_") + "%"

        let items =
            if pattern.isEmpty {
                try await chat.contacts(page: page)
            } else {
                try await chat.searchContacts(page: page, text: pattern)
            }

        return items
    }
}
