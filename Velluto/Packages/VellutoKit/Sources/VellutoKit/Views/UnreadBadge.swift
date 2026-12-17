//
//  UnreadBadge.swift
//  VellutoKit
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI

public struct UnreadBadge: View {
    let count: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ count: String) { self.count = count }

    public var body: some View {
        AppText(verbatim: count, role: .button, tone: .onAccent)
            .monospacedDigit()
            .contentTransition(reduceMotion ? .opacity : .numericText())
            .padding(.horizontal, 6)
            .frame(minWidth: 20, minHeight: 20)
            .background(.vAccent, in: .capsule)
    }
}

#Preview("Obsidian") {
    UnreadBadge("4")
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    UnreadBadge("99+")
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.light)
}
