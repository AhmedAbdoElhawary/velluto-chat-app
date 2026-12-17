//
//  StarredViewModel.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import Observation

@Observable
final class StarredViewModel {
    private let conversation: ConversationRepositoryProtocol
    init(conversation: ConversationRepositoryProtocol) { self.conversation = conversation }

    /// nil until the first load
    var hits: [MessageHit]?
    var toast: AppError?

    func load() async {
        do {
            hits = try await conversation.starredMessages()
        } catch .cancelled {
            return
        } catch {
            hits = hits ?? []
            toast = error
        }
    }

    func unstar(_ hit: MessageHit) async {
        hits?.removeAll { $0.id == hit.id }
        do {
            try await conversation.setStar(false, on: hit.id)
        } catch {
            toast = error
            await load()
        }
    }
}
