//
//  Appearance.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI

enum AppearanceKey {
    static let theme = "velluto.theme"
}

enum AppTheme: String, CaseIterable {
    case obsidian, pearl, automatic

    var title: LocalizedStringResource {
        switch self {
        case .obsidian: Strings.themeObsidian
        case .pearl: Strings.themePearl
        case .automatic: Strings.themeAutomatic
        }
    }

    var scheme: ColorScheme? {
        switch self {
        case .obsidian: .dark
        case .pearl: .light
        case .automatic: nil
        }
    }
}
