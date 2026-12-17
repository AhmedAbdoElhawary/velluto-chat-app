//
//  LatestMessageButton.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct LatestMessageButton: View {
    /// the new messages below that I didn't see
    let count: Int
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onTap) {
            Image(systemName: VImagePath.downArrow)
                .fontWeight(.semibold)
                .foregroundStyle(.vTextPrimary)
                .frame(width: VSize.xl2, height: VSize.xl2)
                .background(.vRaised, in: .circle)
                .overlay { Circle().stroke(.vHairline, lineWidth: VSize.outline) }
                .overlay(alignment: .top) {
                    if count > 0 {
                        UnreadBadge(count.formatted())
                            .fixedSize()
                            .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                    }
                }
                .padding(VSpace.s)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .animation(VMotion.resolved(VMotion.counter, reduce: reduceMotion), value: count)
        .accessibilityLabel(Text(Strings.messageLatest))
        .accessibilityValue(count > 0 ? Text(count, format: .number) : Text(verbatim: ""))
    }
}

#Preview("Obsidian") {
    HStack {
        LatestMessageButton(count: 0) {}
        LatestMessageButton(count: 3) {}
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    HStack {
        LatestMessageButton(count: 0) {}
        LatestMessageButton(count: 12) {}
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.light)
}
