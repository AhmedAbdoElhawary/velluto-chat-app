//
//  GroupDraft.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation

struct GroupDraft {
    /// not counting me, the database checks it too
    static let maxPeople = 32

    var name = ""
    var photo: Data?
    var people: [Contact] = []

    var isValid: Bool { !name.isBlank && photo != nil && !people.isEmpty }
}
