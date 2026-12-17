//
//  BlockedBar.swift
//  Velluto
//
//  Created by ahmed elhawary on 17/12/2026.
//

import SwiftUI
import VellutoKit

/// takes the place of the composer
struct BlockedBar: View {
    let name: String
    let onUnblock: () -> Void

    var body: some View {
        HStack(spacing: VSpace.s) {
            AppText.subhead(Strings.blockedBar(name))
            Spacer()
            Button(action: onUnblock) {
                AppText.message(Strings.blockedUnblock)
                    .frame(minHeight: VSize.xxl)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, VSpace.m)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(.vSurface)
                .frame(height: VSize.outline)
        }
        .background(.vBackground)
    }
}

#Preview("Obsidian") {
    BlockedBar(name: "Elena") {}
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    BlockedBar(name: "Elena") {}
        .preferredColorScheme(.light)
}
