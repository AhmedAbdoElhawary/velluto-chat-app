//
//  GroupDataSource.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation
import Supabase

class GroupDataSource {
    private let client: SupabaseClient
    init(client: SupabaseClient) { self.client = client }

    func myId() async throws -> String {
        try await client.auth.session.user.id.uuidString.lowercased()
    }

    func uploadPhoto(_ data: Data) async throws -> String {
        /// storage only lets me write in my own folder, and a new name skips the cached old photo
        let path = try await "\(myId())/groups/\(UUID().uuidString.lowercased()).jpg"
        try await client.storage.from("avatars")
            .upload(path, data: data, options: FileOptions(contentType: "image/jpeg"))
        return path
    }

    /// after a hand over the photo is in the old admin's folder, so nothing matches and it stays
    func removePhoto(_ url: URL) async throws {
        let path = try await "\(myId())/groups/\(url.lastPathComponent)"
        _ = try await client.storage.from("avatars").remove(paths: [path])
    }

    func create(title: String, photoPath: String, userIds: [String]) async throws -> String {
        let params: [String: AnyJSON] = [
            "title": .string(title),
            "avatar_path": .string(photoPath),
            "members": .array(userIds.map { .string($0) }),
        ]
        return try await client.rpc("create_group", params: params)
            .execute().value
    }

    func update(chatId: String, title: String, photoPath: String?) async throws {
        try await client.rpc(
            "update_group",
            params: ["chat": chatId, "title": title, "avatar_path": photoPath]
        ).execute()
    }

    func members(chatId: String) async throws -> [MemberDTO] {
        try await client.from("chat_members")
            .select("role, profile:profiles(*)")
            .eq("chat_id", value: chatId)
            .order("role")
            .order("joined_at")
            .execute().value
    }

    func add(userIds: [String], chatId: String) async throws {
        let params: [String: AnyJSON] = [
            "chat": .string(chatId),
            "members": .array(userIds.map { .string($0) }),
        ]
        try await client.rpc("add_group_members", params: params).execute()
    }

    func leave(chatId: String) async throws {
        try await client.rpc("leave_group", params: ["chat": chatId]).execute()
    }
}
