//
//  BarButton.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct BarButton: View {
    let label: LocalizedStringResource
    var enable = true
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            AppText.message(label, tone: enable ? .primary : .secondary)
        }
        .disabled(!enable)
    }
}
