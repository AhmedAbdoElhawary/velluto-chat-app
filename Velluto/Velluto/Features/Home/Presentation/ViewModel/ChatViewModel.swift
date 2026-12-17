//
//  Untitled.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Foundation
import Observation

@Observable
final class ChatViewModel {
    private let chat: ChatRepositoryProtocol
    private let searchUseCase: SearchForUserUseCase
    private let chatsUseCase: ChatsUseCase
    private let createGroupUseCase: CreateGroupUseCase
    init(
        chat: ChatRepositoryProtocol,
        searchUseCase: SearchForUserUseCase,
        chatsUseCase: ChatsUseCase,
        createGroupUseCase: CreateGroupUseCase
    ) {
        self.chat = chat
        self.searchUseCase = searchUseCase
        self.chatsUseCase = chatsUseCase
        self.createGroupUseCase = createGroupUseCase
        
    }

    var contacts: [Contact] = []
    var isLoading = false
    var toast: AppError?

    var chats: [Chat] = []
    var isLoadingChats = true
    var hasLoadedChats = false

    var profile: Contact?
    var hits: [MessageHit]?
    var isCreatingGroup = false
    // ------
    
    private var query = ""
    private var page = 0
    private var hasMore = true

    private var chatsPage = 0
    private var hasMoreChats = true
    
    func search(_ text: String) async {
        if !text.isEmpty {
            do { try await Task.sleep(for: .milliseconds(400)) } catch { return }
        }
        
        query = text
        page = 0
        hasMore = true
        await load()
    }

    func loadMore() async {
        guard hasMore, !isLoading else { return }
        await load()
    }

    private func load() async {
        let query = self.query
        let page = self.page
        isLoading = true
        defer { isLoading = false }

        do {
            let items = try await searchUseCase.callback(page: page, text: query)
            /// to cancel any loading old results
            guard query == self.query, page == self.page else { return }
            
            contacts = page == 0 ? items : contacts + items
            hasMore = !items.isEmpty
            self.page += 1
        } catch .cancelled {
            return
        } catch {
            toast = error
        }
    }
    
    // ------
    
    func clear(_ chat: Chat) async -> Bool {
        do {
            try await self.chat.clearChat(id: chat.id)
            await loadChats()
            return true
        } catch {
            toast = error
            return false
        }
    }
    
    func reset() {
        profile = nil
        chats = []
        hasLoadedChats = false
        contacts = []
        hits = nil
    }

    func loadProfile() async {
        if let profile = try? await chat.profile() { self.profile = profile }
    }

    func searchMessages(_ text: String) async {
        guard !text.isBlank else {
            hits = nil
            return
        }
        do { try await Task.sleep(for: .milliseconds(400)) } catch { return }
        do {
            let hits = try await chat.searchMessages(
                text.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            guard !Task.isCancelled else { return }
            self.hits = hits
        } catch .cancelled {
            return
        } catch {
            hits = hits ?? []
            toast = error
        }
    }

    func createGroup(_ draft: GroupDraft) async -> Chat? {
        isCreatingGroup = true
        defer { isCreatingGroup = false }
        do {
            return try await createGroupUseCase.callback(draft)
        } catch {
            toast = error
            return nil
        }
    }

    // ------
    
    func loadChats() async {
        chatsPage = 0
        hasMoreChats = true
        await fetchChats()
    }

    func loadMoreChats() async {
        guard hasMoreChats, !isLoadingChats else { return }
        await fetchChats()
    }

    func listenToChats() async {
        do {
            for await items in try await chat.chatChanges() {
                /// its last message was deleted, so the chat isn't listed anymore
                if items.isEmpty { await loadChats() } else { upsert(items) }
            }
        } catch .cancelled {
            return
        } catch {
            toast = error
        }
    }

    private func upsert(_ items: [Chat]) {
        let ids = Set(items.map(\.id))
        chats = (items + chats.filter { !ids.contains($0.id) })
            .sorted { ($0.lastAt ?? .distantPast) > ($1.lastAt ?? .distantPast) }
    }

    private func fetchChats() async {
        let page = chatsPage
        isLoadingChats = true
        defer { isLoadingChats = false; hasLoadedChats = true }
        do {
            let items = try await chatsUseCase.callback(page: page)
            if page == 0 { chats = items } else { upsert(items) }
            hasMoreChats = !items.isEmpty
            chatsPage += 1
        } catch .cancelled {
            return
        } catch {
            toast = error
        }
    }
}
