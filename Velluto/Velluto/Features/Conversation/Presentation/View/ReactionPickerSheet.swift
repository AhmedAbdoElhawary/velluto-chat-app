//
//  ReactionPickerSheet.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct ReactionPickerSheet: View {
    let selected: Reactions?
    let onPick: (Reactions?) -> Void

    var body: some View {
        ScrollView {
            AppText.headerName(Strings.messageCustomReaction)
                .padding(.vertical, VSpace.m)

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: VSize.xxl))],
                spacing: VSpace.m
            ) {
                ForEach(Reactions.custom, id: \.self) { reaction in
                    ReactionButton(
                        imagePath: reaction.imagePath,
                        isSelected: reaction == selected
                    ) {
                        onPick(reaction == selected ? nil : reaction)
                    }
                }
            }
            .padding(.horizontal, VSpace.m)
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview("Obsidian") {
    ReactionPickerSheet(selected: .custom[0]) { _ in }
        .background(.vSurface)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ReactionPickerSheet(selected: .custom[0]) { _ in }
        .background(.vSurface)
        .preferredColorScheme(.light)
}
