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

    func emailCodeValidation(email: String, code: String) async throws {
        try await client.auth.verifyOTP(email: email, token: code, type: .email)
    }

    func emailHasAccount(email: String) async throws -> Bool {
        try await client.rpc("email_has_account", params: ["email": email])
            .execute().value
    }

    func saveProfile(profile: UserProfileSetup) async throws -> PostgrestResponse<Void> {
        let row = try await getUserDTO(profile: profile)
        
        return try await self.client.from("profiles").upsert(
            row,
            returning: .minimal
        ).execute()
    }

    private func getUserDTO(profile: UserProfileSetup) async throws -> UserDTO {
        let id = try await client.auth.session.user.id.uuidString
            .lowercased()

        let path = try await getImage(id: id, profile: profile)
            
        let row = UserDTO(
            id: id,
            name: profile.name,
            username: profile.username,
            about: profile.about,
            avatarPath: path
        )
        return row
    }

    
    private func getImage(id: String, profile: UserProfileSetup) async throws -> String? {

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
       
        return path
    }
    
    func createPassword(password: String) async throws {
        try await client.auth.update(
            user: UserAttributes(password: password)
        )
    }

    var currentUserId: String? { client.auth.currentUser?.id.uuidString }

    func accountStatus() async throws -> AccountStatus {
        let status: String? = try await client.rpc("account_status").execute().value
        return switch status {
        case "needs_profile": .needsProfile
        case "needs_password": .needsPassword
        case "ready": .ready
        default: .signedOut
        }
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

    func signIn(email: String, password: String) async throws {
        try await client.auth.signIn(email: email, password: password)
    }

    /// the signin function swaps the username for the email on the server
    func signIn(username: String, password: String) async throws {
        let tokens: SessionTokens = try await client.functions.invoke(
            "sign-in",
            options: FunctionInvokeOptions(body: ["username": username, "password": password])
        )
        try await client.auth.setSession(
            accessToken: tokens.accessToken,
            refreshToken: tokens.refreshToken
        )
    }

    func loginNeedsPassword(login: String) async throws -> Bool {
        try await client.rpc("login_needs_password", params: ["login": login])
            .execute().value
    }

    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
    }

    func resetCodeValidation(email: String, code: String) async throws {
        try await client.auth.verifyOTP(email: email, token: code, type: .recovery)
    }

    func signOut() async {
        try? await client.auth.signOut(scope: .local)
    }

    func deleteAccount() async throws {
        let id = try await client.auth.session.user.id.uuidString.lowercased()
        /// the avatar isnt tied to the user data, so deleting the user leaves it behind
        /// a folder has no id, the groups one holds the group photos
        let photos = try await client.storage.from("avatars").list(path: id)
            .filter { $0.id != nil }
            .map { "\(id)/\($0.name)" }
        if !photos.isEmpty {
            _ = try await client.storage.from("avatars").remove(paths: photos)
        }
        try await client.rpc("delete_account").execute()
        await signOut()
    }

    func signedOutEvents() -> AsyncStream<Void> {
        let changes = client.auth.authStateChanges
        return AsyncStream { continuation in
            let task = Task {
                for await (event, _) in changes where event == .signedOut {
                    continuation.yield()
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

nonisolated private struct SessionTokens: Decodable {
    let accessToken: String
    let refreshToken: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
    }
}
