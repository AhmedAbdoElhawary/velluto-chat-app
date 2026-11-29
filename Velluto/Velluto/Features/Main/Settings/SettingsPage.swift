//
//  SettingsList.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import SwiftUI
import VellutoKit

struct SettingsPage: View {
    var body: some View {
        Color.vBackground.ignoresSafeArea()
    }
}

#Preview("Obsidian") {
    SettingsPage()
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    SettingsPage()
        .preferredColorScheme(.light)
}
