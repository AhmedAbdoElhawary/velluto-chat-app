//
//  GroupRepositoryImpl.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

class GroupRepositoryImpl: GroupRepositoryProtocol {
    private let data: GroupDataSource
    init(data: GroupDataSource) { self.data = data }

    func create(_ draft: GroupDraft) async throws(AppError) -> Chat {
        guard let photo = draft.photo else { throw .invalidInput }
        return try await withAppError {
            let path = try await self.data.uploadPhoto(photo)
            let id = try await self.data.create(
                title: draft.name,
                photoPath: path,
                userIds: draft.people.map(\.id)
            )
            return self.chat(id: id, title: draft.name, photo: path.avatarURL)
        }
    }

    func update(_ chat: Chat, name: String, photo: Data?) async throws(AppError) -> Chat {
        try await withAppError {
            var path: String?
            if let photo { path = try await self.data.uploadPhoto(photo) }
            try await self.data.update(chatId: chat.id, title: name, photoPath: path)
            /// the group is saved by now, so the cleanup shouldn't fail it or keep me waiting
            if photo != nil, let oldPhoto = chat.imageSource {
                Task { try? await self.data.removePhoto(oldPhoto) }
            }
            return self.chat(id: chat.id, title: name, photo: path?.avatarURL ?? chat.imageSource)
        }
    }

    private func chat(id: String, title: String, photo: URL?) -> Chat {
        Chat(id: id, kind: .group, title: title, avatarPath: photo, lastBody: nil, lastAt: nil)
    }

    func members(chatId: String) async throws(AppError) -> [Member] {
        try await withAppError {
            let myId = try await self.data.myId()
            return try await self.data.members(chatId: chatId).map { $0.member(myId: myId) }
        }
    }

    func add(_ contacts: [Contact], chatId: String) async throws(AppError) {
        try await withAppError {
            try await self.data.add(userIds: contacts.map(\.id), chatId: chatId)
        }
    }

    func leave(chatId: String) async throws(AppError) {
        try await withAppError { try await self.data.leave(chatId: chatId) }
    }
}
