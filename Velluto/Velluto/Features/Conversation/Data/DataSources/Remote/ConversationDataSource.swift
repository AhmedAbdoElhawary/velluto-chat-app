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
    private static let olderPageSize = 100
    
    func myId() async throws -> String {
        /// facing some issue of combatabilty, and get this from claude:
        /// swift prints a uuid in capitals, postgres in small letters
        try await client.auth.session.user.id.uuidString.lowercased()
    }

    func openDirectChat(userId: String) async throws -> String {
        try await client.rpc("open_direct_chat", params: ["other": userId])
            .execute().value
    }

    func room(chatId: String) async throws -> ConversationRoomDTO {
        try await room(chatId: chatId, from: 0, count: Self.pageSize)
    }

    func olderRoom(chatId: String, loaded: Int) async throws -> ConversationRoomDTO {
        try await room(chatId: chatId, from: loaded, count: Self.olderPageSize)
    }

    private func room(chatId: String, from: Int, count: Int) async throws -> ConversationRoomDTO {
        try await client.from("chats")
            .select(
                "id, kind, title, avatar_path, members:profiles!chat_members(*), messages(*, is_hidden, sender:profiles!messages_sender_id_fkey(*), quoted(sender_id, body), stars:message_stars(message_id))"
            )
            .eq("id", value: chatId)
            .order("created_at", ascending: false, referencedTable: "messages")
            /// group events are made at the same moment, and the pages must not mix them
            .order("id", referencedTable: "messages")
            .range(from: from, to: from + count - 1, referencedTable: "messages")
            .single()
            .execute().value
    }
    
    func messages(chatId: String) async throws -> [MessageDTO] {
        try await client.from("messages")
            .select("*, is_hidden")
            .eq("chat_id", value: chatId)
            .order("created_at", ascending: false)
            .limit(Self.pageSize)
            .execute().value
    }

    func sendMessage(_ message: NewMessageDTO) async throws -> MessageDTO {
        try await client.from("messages")
            .insert(message, returning: .representation)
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

    func star(messageId: String) async throws {
        /// it may be starred already from another phone
        try await client.from("message_stars")
            .upsert(
                ["message_id": messageId],
                onConflict: "user_id,message_id",
                returning: .minimal,
                ignoreDuplicates: true
            )
            .execute()
    }

    func unstar(messageId: String) async throws {
        try await client.from("message_stars")
            .delete(returning: .minimal)
            .eq("message_id", value: messageId)
            .execute()
    }

    func starredMessages() async throws -> [MessageHitDTO] {
        try await client.rpc("starred_messages").execute().value
    }

    func deleteMessage(id: String) async throws {
        try await client.rpc("delete_message", params: ["message": id]).execute()
    }

    func reportMessage(id: String) async throws {
        try await client.rpc("report_message", params: ["message": id]).execute()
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
