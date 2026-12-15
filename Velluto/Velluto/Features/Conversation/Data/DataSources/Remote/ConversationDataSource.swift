//
//  ConversationDataSource.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Foundation
import Supabase

class ConversationDataSource {
    private let client: SupabaseClient
    init(client: SupabaseClient) { self.client = client }

    private static let pageSize = 20
    
    func myId() async throws -> String {
        /// facing some issue of combatabilty, and get this from claude:
        /// swift prints a uuid in capitals, postgres in small letters
        try await client.auth.session.user.id.uuidString.lowercased()
    }

    func openDirectChat(userId: String) async throws -> String {
        try await client.rpc("open_direct_chat", params: ["other": userId])
            .execute().value
    }

    func createGroup(title: String, userIds: [String]) async throws -> String {
        let params: [String: AnyJSON] = [
            "title": .string(title),
            "members": .array(userIds.map { .string($0) }),
        ]
        return try await client.rpc("create_group", params: params)
            .execute().value
    }

    func room(chatId: String) async throws -> ConversationRoomDTO {
        try await client.from("chats")
            .select("id, kind, title, members:profiles!chat_members(*), messages(*)")
            .eq("id", value: chatId)
            .order("created_at", ascending: false, referencedTable: "messages")
            .limit(Self.pageSize, referencedTable: "messages")
            .single()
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
    
    func editMessage(id: String, body: String) async throws -> MessageDTO {
        try await client.from("messages")
            .update(["body": body], returning: .representation)
            .eq("id", value: id)
            .single()
            .execute().value
    }

    func react(messageId: String, reaction: String?) async throws -> MessageDTO {
        try await client.rpc("react", params: ["message": messageId, "reaction": reaction])
            .single()
            .execute().value
    }

    func markRead(chatId: String) async throws {
        try await client.rpc("mark_read", params: ["chat": chatId]).execute()
    }

    func messageChanges(chatId: String) -> AsyncStream<MessageDTO> {
        let client = client
        let channel = client.channel("chat:\(chatId):\(UUID())")
        let changes = channel.postgresChange(
            AnyAction.self,
            table: "messages",
            filter: .eq("chat_id", value: chatId)
        )
        return AsyncStream { continuation in
            let task = Task {
                try? await channel.subscribeWithError()
                for message in (try? await self.messages(chatId: chatId))?.reversed() ?? [] {
                    continuation.yield(message)
                }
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
