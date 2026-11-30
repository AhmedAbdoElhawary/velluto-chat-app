//
//  BlockedUsers.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct BlockedUsersPage: View {
    var body: some View {
        Color.vBackground.ignoresSafeArea()
    }
}

#Preview("Obsidian") {
    BlockedUsersPage()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    BlockedUsersPage()
        .preferredColorScheme(.light)
}

