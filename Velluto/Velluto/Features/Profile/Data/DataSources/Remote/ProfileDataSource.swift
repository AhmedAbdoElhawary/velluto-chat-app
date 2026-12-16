//
//  ProfileDataSource.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import Foundation
import Supabase

class ProfileDataSource {
    private let client: SupabaseClient
    init(client: SupabaseClient) { self.client = client }

    var email: String? { client.auth.currentUser?.email }

    private func myId() async throws -> String {
        try await client.auth.session.user.id.uuidString.lowercased()
    }

    func update(name: String, about: String?, photoPath: String?) async throws -> UserDTO {
        /// about is sent even when it's null, or clearing it would keep the old one
        var row: [String: AnyJSON] = [
            "name": .string(name),
            "about": about.map { .string($0) } ?? .null,
        ]
        if let photoPath { row["avatar_path"] = .string(photoPath) }
        return try await update(row)
    }

    func update(username: String) async throws -> UserDTO {
        try await update(["username": .string(username)])
    }

    private func update(_ row: [String: AnyJSON]) async throws -> UserDTO {
        try await client.from("profiles")
            .update(row)
            .eq("id", value: myId())
            .select()
            .single()
            .execute().value
    }

    func uploadPhoto(_ data: Data) async throws -> String {
        /// a new name skips the cached old photo
        let path = try await "\(myId())/\(UUID().uuidString.lowercased()).jpg"
        try await client.storage.from("avatars")
            .upload(path, data: data, options: FileOptions(contentType: "image/jpeg"))
        return path
    }

    
    func removeOldPhotos(keeping path: String) async throws {
        let id = try await myId()
        /// a folder has no id, the groups one holds the group photos
        let old = try await client.storage.from("avatars").list(path: id)
            .filter { $0.id != nil }
            .map { "\(id)/\($0.name)" }
            .filter { $0 != path }
        guard !old.isEmpty else { return }
        _ = try await client.storage.from("avatars").remove(paths: old)
    }

    func changeEmail(to email: String) async throws {
        _ = try await client.auth.update(user: UserAttributes(email: email))
    }

    func verifyEmailChange(email: String, code: String) async throws {
        do {
            try await client.auth.verifyOTP(email: email, token: code, type: .emailChange)
        } catch is DecodingError {
            /// the first of the two codes answers with a message only, the sdk can't decode it
        }
    }

    func checkPassword(_ password: String) async throws {
        try await client.auth.signIn(email: email ?? "", password: password)
    }

    func changePassword(to password: String) async throws {
        _ = try await client.auth.update(user: UserAttributes(password: password))
    }

    func signOutOthers() async throws {
        try await client.auth.signOut(scope: .others)
    }
}
