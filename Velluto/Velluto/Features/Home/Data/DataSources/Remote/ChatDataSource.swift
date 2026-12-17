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

    func profile() async throws -> UserDTO {
        let id = try await client.auth.session.user.id
        return try await client.from("profiles")
            .select()
            .eq("id", value: id)
            .single()
            .execute().value
    }

    func users(page: Int) async throws -> [UserDTO] {
        let id = try await client.auth.session.user.id
        let from = page * Self.pageSize
        return try await client.from("profiles")
            .select()
            .neq("id", value: id)
            .eq("is_blocked", value: false)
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
            .eq("is_blocked", value: false)
            .ilike("username", pattern: text)
            .order("username")
            .range(from: from, to: from + Self.pageSize - 1)
            .execute().value
    }
    
    func searchMessages(_ text: String) async throws -> [MessageHitDTO] {
        try await client.rpc("search_messages", params: ["query": text])
            .execute().value
    }

    func chats(page: Int) async throws -> [ChatDTO] {
        let from = page * Self.pageSize
        return try await client.rpc("my_chats")
            .range(from: from, to: from + Self.pageSize - 1)
            .execute().value
    }

    private func chat(id: String) async throws -> [ChatDTO] {
        try await client.rpc("my_chats").eq("id", value: id).execute().value
    }

    func chatChanges() async throws -> AsyncStream<[ChatDTO]> {
        let client = client
        let myId = try await client.auth.session.user.id.uuidString.lowercased()
        let channel = client.channel("chats:\(UUID())")
        let (changes, change) = AsyncStream<String?>.makeStream()
        let subscriptions = [
            /// nil reloads the first page, messages may be missed while disconnected
            channel.onSystem { change.yield(nil) },
            channel.onPostgresChange(InsertAction.self, table: "messages") {
                change.yield($0.record["chat_id"]?.stringValue)
            },
            channel.onPostgresChange(UpdateAction.self, table: "messages") {
                change.yield($0.record["chat_id"]?.stringValue)
            },
            channel.onPostgresChange(
                UpdateAction.self,
                table: "chat_members",
                filter: .eq("user_id", value: myId)
            ) {
                change.yield($0.record["chat_id"]?.stringValue)
            },
        ]
        return AsyncStream { continuation in
            let task = Task {
                while !Task.isCancelled, (try? await channel.subscribeWithError()) == nil {
                    try? await Task.sleep(for: .seconds(5))
                }
                for await chatId in changes {
                    let chats = if let chatId {
                        try? await self.chat(id: chatId)
                    } else {
                        try? await self.chats(page: 0)
                    }
                    if let chats { continuation.yield(chats) }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in
                task.cancel()
                subscriptions.forEach { $0.cancel() }
                Task { await client.removeChannel(channel) }
            }
        }
    }
    
    func clearChat(id: String) async throws {
    try await client.rpc("clear_chat", params: ["chat": id]).execute()
    }
}
