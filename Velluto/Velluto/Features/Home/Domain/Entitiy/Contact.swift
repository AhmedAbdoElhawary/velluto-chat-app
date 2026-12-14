//
//  Contact.swift
//  Velluto
//
//  Created by ahmed elhawary on 14/12/2026.
//

/// naming Contact not good for me, i prefered to named it User, but it has some imbeded nameing that makes some conflict
struct Contact: Identifiable, Hashable {
    let id: String
    let name: String
    let username: String
    let about: String?
    let avatarPath: String?

    var nameShortCut: String {
        String(name.split(separator: " ").prefix(2).compactMap(\.first)).uppercased()
    }

}
