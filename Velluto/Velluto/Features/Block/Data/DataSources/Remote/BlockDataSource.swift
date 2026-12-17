//
//  BlockDataSource.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

import Supabase

class BlockDataSource {
    private let client: SupabaseClient
    init(client: SupabaseClient) { self.client = client }

    func blockedUsers() async throws -> [UserDTO] {
        let blocks: [BlockDTO] = try await client.from("blocks")
            .select("user:profiles!blocks_blocked_id_fkey(*)")
            .order("created_at", ascending: false)
            .execute().value
        return blocks.map(\.user)
    }

    func block(userId: String) async throws {
        /// it may be blocked already from another phone
        try await client.from("blocks")
            .upsert(
                ["blocked_id": userId],
                onConflict: "user_id,blocked_id",
                returning: .minimal,
                ignoreDuplicates: true
            )
            .execute()
    }

    func unblock(userId: String) async throws {
        try await client.from("blocks")
            .delete(returning: .minimal)
            .eq("blocked_id", value: userId)
            .execute()
    }

    func report(userId: String) async throws {
        try await client.rpc("report_user", params: ["person": userId]).execute()
    }
}

nonisolated private struct BlockDTO: Decodable {
    let user: UserDTO
}
