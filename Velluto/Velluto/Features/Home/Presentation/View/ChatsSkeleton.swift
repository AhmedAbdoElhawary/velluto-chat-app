//
//  ChatsSkeleton.swift
//  Velluto
//
//  Created by ahmed elhawary on 30/11/2026.
//

import SwiftUI
import VellutoKit

struct ChatsSkeleton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isDim = false
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView{
                ForEach(0..<10, id: \.self) { _ in
                    ChatRow(chat: Chat.mockForLoading)
                }
            }
        }
        .redacted(reason: .placeholder)
        .animation(reduceMotion ? nil : VMotion.skeletonPulse.repeatForever()) {
            $0.opacity(isDim ? VMotion.skeletonDim : 1)
        }
        .onAppear { isDim = !reduceMotion }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(Strings.chatsLoading))
    }
}

#Preview("Obsidian") {
    ChatsSkeleton()
        .frame(maxHeight: .infinity, alignment: .top)
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ChatsSkeleton()
        .frame(maxHeight: .infinity, alignment: .top)
        .background(.vBackground)
        .preferredColorScheme(.light)
}
