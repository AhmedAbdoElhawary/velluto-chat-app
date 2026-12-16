//
//  InfoHeader.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct InfoHeader: View {
    let title: String
    let imageURL: URL?
    let subtitle: Text

    var body: some View {
        VStack(spacing: VSpace.xs) {
            UserImage(size: .large, title: title, imageURL: imageURL)
                .padding(.bottom, VSpace.s)
                .accessibilityHidden(true)
            AppText(verbatim: title, role: .display, lineLimit: 2)
                .multilineTextAlignment(.center)
            AppText(subtitle, role: .subhead)
        }
        .frame(maxWidth: .infinity)
    }
}
