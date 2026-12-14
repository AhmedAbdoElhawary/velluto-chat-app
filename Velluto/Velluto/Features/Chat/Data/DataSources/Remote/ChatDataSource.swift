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

    func searchUsers(page: Int, username: String) async throws -> [UserDTO] {
        let query = username.usernameLowercasedNormalized
        guard !query.isEmpty else { return [] }

        let id = try await client.auth.session.user.id
        let from = page * Self.pageSize

        let pattern = query.replacingOccurrences(of: "_", with: "\\_") + "%"
        return try await client.from("profiles")
            .select()
            .neq("id", value: id)
            .ilike("username", pattern: pattern)
            .order("username")
            .range(from: from, to: from + Self.pageSize - 1)
            .execute().value
    }

    func openDirectChat(userId: String) async throws -> String {
        try await client.rpc("open_direct_chat", params: ["other": userId])
            .execute().value
    }

    func messages(chatId: String) async throws -> [MessageDTO] {
        try await client.from("messages")
            .select()
            .eq("chat_id", value: chatId)
            .order("created_at", ascending: false)
            .limit(Self.pageSize)
            .execute().value
    }

    func sendMessage(chatId: String, body: String) async throws -> MessageDTO {
        try await client.from("messages")
            .insert(["chat_id": chatId, "body": body], returning: .representation)
            .single()
            .execute().value
    }

    func newMessages(chatId: String) -> AsyncStream<MessageDTO> {
        let client = client
        let channel = client.channel("chat:\(chatId)")
        let inserts = channel.postgresChange(
            InsertAction.self,
            table: "messages",
            filter: .eq("chat_id", value: chatId)
        )
        return AsyncStream { continuation in
            let task = Task {
                try? await channel.subscribeWithError()
                for await insert in inserts {
                    if let message = try? insert.decodeRecord(as: MessageDTO.self, decoder: AnyJSON.decoder) {
                        continuation.yield(message)
                    }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in
                task.cancel()
                Task { await client.removeChannel(channel) }
            }
        }
    }
    func editMessage(id: String, body: String) async throws -> MessageDTO {
        try await client.from("messages")
            .update(["body": body], returning: .representation)
            .eq("id", value: id)
            .single()
            .execute().value
    }

    func messageChanges(chatId: String) -> AsyncStream<MessageDTO> {
        let client = client
        let channel = client.channel("chat:\(chatId)")
        let changes = channel.postgresChange(
            AnyAction.self,
            table: "messages",
            filter: .eq("chat_id", value: chatId)
        )
        return AsyncStream { continuation in
            let task = Task {
                try? await channel.subscribeWithError()
                for await change in changes {
                    let message: MessageDTO? = switch change {
                    case .insert(let action): try? action.decodeRecord(decoder: AnyJSON.decoder)
                    case .update(let action): try? action.decodeRecord(decoder: AnyJSON.decoder)
                    case .delete: nil
                    }
                    if let message { continuation.yield(message) }
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in
                task.cancel()
                Task { await client.removeChannel(channel) }
            }
        }
    }
}
