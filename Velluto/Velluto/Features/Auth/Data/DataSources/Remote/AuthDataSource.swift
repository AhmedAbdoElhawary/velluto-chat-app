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
        try await client.auth.verifyOTP(
            email: email,
            token: code,
            type: .email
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
}
