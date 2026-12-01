//
//  ChatsEmptyView.swift
//  Velluto
//
//  Created by ahmed elhawary on 30/11/2026.
//

import SwiftUI
import VellutoKit

struct ChatsEmptyView: View {
    let onStart: () -> Void

    var body: some View {
        ContentUnavailableView {
            VStack(spacing: VSpace.x24) {
                BubblesGlyph()
                AppText.display(Strings.chatsEmptyTitle)
            }
        } description: {
            AppText(Strings.chatsEmptyBody, role: .message, tone: .secondary, lineLimit: nil)
        } actions: {
            PrimaryButton(label: Strings.chatsStartChat, onTap: onStart)
                .fixedSize()
        }
    }
}

private struct BubblesGlyph: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.s) {
            GlyphBubble(isSent: false)
            GlyphBubble(isSent: true)
                .padding(.leading, VSpace.xxl + VSpace.m)
        }
        .phaseAnimator(reduceMotion ? [0] : [-VMotion.floatOffset, VMotion.floatOffset]) { content, y in
            content.offset(y: y)
        } animation: { _ in
            VMotion.float
        }
        .accessibilityHidden(true)
    }
}

private struct GlyphBubble: View {
    let isSent: Bool

    var body: some View {
        Capsule()
            .fill(isSent ? .vTextSecondary : .vHairline)
            .frame(width: isSent ? VSize.xl : VSize.xxl, height: VSize.s)
            .padding(.horizontal, VSpace.x24)
            .padding(.vertical, VSpace.m)
            .background(
                isSent ? .vAccent : .vRaised,
                in: .rect(cornerRadii: RectangleCornerRadii(
                    topLeading: VRadius.bubble,
                    bottomLeading: isSent ? VRadius.bubble : VRadius.bubbleTail,
                    bottomTrailing: isSent ? VRadius.bubbleTail : VRadius.bubble,
                    topTrailing: VRadius.bubble
                ))
            )
    }
}

#Preview("Obsidian") {
    ChatsEmptyView {}
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ChatsEmptyView {}
        .background(.vBackground)
        .preferredColorScheme(.light)
}
