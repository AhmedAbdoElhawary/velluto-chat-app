//
//  UserDTO.swift
//  Velluto
//
//  Created by ahmed elhawary on 12/12/2026.
//

nonisolated struct UserDTO: Codable {
    let id: String
    let name: String
    let username: String
    let about: String?
    let avatarPath: String?

    enum CodingKeys: String, CodingKey {
        case id, name, username, about
        case avatarPath = "avatar_path"
    }
}

extension UserDTO {
    var contact: Contact {
        Contact(id: id, name: name, username: username, about: about, avatarPath: avatarPath?.avatarURL)
    }
}
