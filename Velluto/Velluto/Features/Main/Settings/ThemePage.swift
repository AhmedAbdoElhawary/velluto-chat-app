//
//  BlockedUsers.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct ThemePage: View {
    var body: some View {
        Color.vBackground.ignoresSafeArea()
    }
}

#Preview("Obsidian") {
    ThemePage()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ThemePage()
        .preferredColorScheme(.light)
}

