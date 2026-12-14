//
//  Untitled.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

import Observation

@Observable
final class ChatViewModel {
    private let searchUseCase: SearchUseCase
    init(searchUseCase: SearchUseCase) { self.searchUseCase = searchUseCase }

    var contacts: [Contact] = []
    var isLoading = false
    var toast: AppError?

    private var query = ""
    private var page = 0
    private var hasMore = true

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
        isLoading = false
    }
}
