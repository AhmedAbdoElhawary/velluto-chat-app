//
//  ConversationViewModel.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Observation

@Observable
final class ConversationViewModel {
    private let target: ChatTarget
    private let conversation: ConversationRepositoryProtocol
    init(target: ChatTarget, conversation: ConversationRepositoryProtocol) {
        self.target = target
        self.conversation = conversation
    }

    var room: ConversationRoom?
    var toast: AppError?

    var title: String { room?.chat.title ?? target.title }

    func open() async {
        do {
            room = try await conversation.openChat(target)
        } catch .cancelled {
            return
        } catch {
            toast = error
        }
    }
}

