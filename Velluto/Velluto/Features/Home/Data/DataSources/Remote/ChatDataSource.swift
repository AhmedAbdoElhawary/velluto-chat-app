//
//  ChatDataSource.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Foundation
import Supabase

class ChatDataSource {
    private let client: SupabaseClient
    init(client: SupabaseClient) { self.client = client }

    private static let pageSize = 20

    func users(page: Int) async throws -> [UserDTO] {
        let id = try await client.auth.session.user.id
        let from = page * Self.pageSize
        return try await client.from("profiles")
            .select()
            .neq("id", value: id)
            .order("username")
            .range(from: from, to: from + Self.pageSize - 1)
            .execute().value
    }

    func searchUsers(page: Int, text: String) async throws -> [UserDTO] {
        let id = try await client.auth.session.user.id
        let from = page * Self.pageSize

        return try await client.from("profiles")
            .select()
            .neq("id", value: id)
            .ilike("username", pattern: text)
            .order("username")
            .range(from: from, to: from + Self.pageSize - 1)
            .execute().value
    }
    
    func chats(page: Int) async throws -> [ChatDTO] {
        let from = page * Self.pageSize
        return try await client.rpc("my_chats")
            .range(from: from, to: from + Self.pageSize - 1)
            .execute().value
    }
    
    func openDirectChat(userId: String) async throws -> String {
        try await client.rpc("open_direct_chat", params: ["other": userId])
            .execute().value
    }
}
