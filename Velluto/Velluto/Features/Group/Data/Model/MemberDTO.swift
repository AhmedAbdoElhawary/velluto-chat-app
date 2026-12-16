//
//  MemberDTO.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

nonisolated struct MemberDTO: Decodable {
    let role: String
    let profile: UserDTO
}

extension MemberDTO {
    func member(myId: String) -> Member {
        Member(contact: profile.contact, isAdmin: role == "admin", isMe: profile.id == myId)
    }
}
