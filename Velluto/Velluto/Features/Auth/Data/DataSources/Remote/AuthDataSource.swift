//
//  AuthDataSource.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//

import Foundation
import Supabase

class AuthDataSource {
    private let client: SupabaseClient
    init(client: SupabaseClient) { self.client = client }

    func emailValidation(email: String) async throws {
        try await client.auth.signInWithOTP(email: email)
    }

    func emailCodeValidation(email: String, code: String) async throws -> AuthResponse {
         return try await client.auth.verifyOTP(
            email: email,
            token: code,
            type: .email
        )

    }

    func saveProfile(profile: UserProfileSetup) async throws -> PostgrestResponse<Void> {
        /// storage rls compares to auth.uid()::text, and that one is lowercase
        let id = try await client.auth.session.user.id.uuidString
            .lowercased()

        var path: String?
        if let image = profile.image {
            let file = "\(id)/avatar.jpg"
            try await self.client.storage.from("avatars")
                .upload(
                    file,
                    data: image,
                    options: FileOptions(
                        contentType: "image/jpeg",
                        upsert: true
                    )
                )
            path = file
        }
        let row = UserDTO(
            id: id,
            name: profile.name,
            username: profile.username,
            about: profile.about,
            avatarPath: path
        )
        return try await self.client.from("profiles").upsert(
            row,
            returning: .minimal
        ).execute()
    }

    func createPassword(password: String) async throws {
        try await client.auth.update(
            user: UserAttributes(
                password: password,
                data: ["onboarded": true]
            )
        )

    }

    func accountStatus() async throws -> AccountStatus {
        guard let user = client.auth.currentUser else { return .signedOut }
        if user.userMetadata["onboarded"] == true { return .ready }
        let count = try? await client.from("profiles")
            .select("id", head: true, count: .exact)
            .eq("id", value: user.id)
            .execute().count
        return count == 1 ? .needsPassword : .needsProfile
    }

    func isUsernameAvailable(username: String) async throws -> Bool {
        let id = try await self.client.auth.session.user.id
        let count = try await self.client.from("profiles")
            .select("id", head: true, count: .exact)
            .eq("username", value: username)
            .neq("id", value: id)
            .execute().count

        return count == 0
    }
}
