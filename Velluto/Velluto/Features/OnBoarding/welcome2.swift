//
//  Welcome1.swift
//  Velluto
//
//  Created by ahmed elhawary on 24/11/2026.
//

import Playgrounds
import SwiftUI
import VellutoKit

struct Welcome2: View {
    var body: some View {
        WelcomeSkiltone(
            title: Strings.welcome2Title,
            subtitle: Strings.welcome2Subtitle,
            content: VStack(alignment: .leading, spacing: VSpace.xm) {
                ReactionBar(reactions: .heart){reac in
                    
                }
                ChatBubble(Strings.welcome2Bubble)
            }
            .accessibilityHidden(true)
        )

    }
}
