//
//  Welcome1.swift
//  Velluto
//
//  Created by ahmed elhawary on 24/11/2026.
//

import Playgrounds
import SwiftUI
import VellutoKit

struct Welcome3: View {
    var body: some View {
        WelcomeSkiltone(
            title: Strings.welcome3Title,
            subtitle: Strings.welcome3Subtitle,
            content: Image(systemName: VImagePath.lock)
                .font(.system(size: VSize.l, weight: .medium))
                .foregroundStyle(.vTextPrimary)
                .frame(width: VSize.lock, height: VSize.lock)
                .background(.vSurface, in: .circle)
                .background {
                    Circle()
                        .strokeBorder(.vHairline, lineWidth: VSize.outline)
                        .frame(width: VSize.lockRing, height: VSize.lockRing)
                }
                .accessibilityHidden(true)
        )

    }
}
