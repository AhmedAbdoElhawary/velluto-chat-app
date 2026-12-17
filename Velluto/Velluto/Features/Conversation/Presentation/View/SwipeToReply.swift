//
//  SwipeToReply.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct SwipeToReply: ViewModifier {
    let isEnabled: Bool
    let onReply: () -> Void

    @GestureState(resetTransaction: Transaction(animation: VMotion.swipeRelease))
    private var distance: CGFloat = 0
    @State private var isPast = false
    @State private var passCount = 0
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// how far it went from the leading edge, zero when it's a scroll
    private func distance(of value: DragGesture.Value) -> CGFloat {
        let width = layoutDirection == .rightToLeft ? -value.translation.width : value.translation.width
        return width > abs(value.translation.height) ? width : 0
    }

    func body(content: Content) -> some View {
        content
            .offset(x: reduceMotion ? 0 : VMotion.swipeOffset(distance))
            .background(alignment: .leading) {
                Image(systemName: VImagePath.reply)
                    .foregroundStyle(.vTextSecondary)
                    .symbolEffect(.bounce, value: reduceMotion ? 0 : passCount)
                    .opacity(min(distance / VMotion.swipeThreshold, 1))
                    .accessibilityHidden(true)
            }
            /// simultaneous, or the list can't scroll from a bubble
            .simultaneousGesture(
                DragGesture(minimumDistance: VMotion.swipeMinimum, coordinateSpace: .global)
                    .updating($distance) { value, state, _ in state = distance(of: value) }
                    .onEnded { value in
                        if distance(of: value) >= VMotion.swipeThreshold { onReply() }
                    },
                isEnabled: isEnabled
            )
            .onChange(of: distance) { _, new in
                if new == 0 {
                    isPast = false
                } else if new >= VMotion.swipeThreshold, !isPast {
                    isPast = true
                    passCount += 1
                }
            }
            .vHaptic(VHaptic.onReplyThreshold, trigger: passCount)
            .accessibilityActions {
                if isEnabled { Button(action: onReply) { Text(Strings.messageReply) } }
            }
    }
}

extension View {
    func swipeToReply(isEnabled: Bool, _ onReply: @escaping () -> Void) -> some View {
        modifier(SwipeToReply(isEnabled: isEnabled, onReply: onReply))
    }
}
