import SwiftUI

public struct ReactionBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    let selected: String?

    private static let reactions = [
        VImagePath.heart, VImagePath.thumbsUp, VImagePath.smile,
        VImagePath.flame, VImagePath.exclamation, VImagePath.question,
    ]

    public init(selected: String? = nil) {
        self.selected = selected
    }

    public var body: some View {
        HStack(spacing: VSpace.xs) {
            ForEach(Array(Self.reactions.enumerated()), id: \.element) { index, reaction in
                Image(systemName: reaction)
                    .font(.system(size: VSize.m, weight: .medium))
                    .foregroundStyle(reaction == selected ? .vOnAccent : .vTextPrimary)
                    .frame(width: VSize.xl2, height: VSize.xl2)
                    .background(reaction == selected ? .vAccent : .clear, in: .circle)
                    .scaleEffect(isShown || reduceMotion ? 1 : VMotion.reactionStartScale)
                    .opacity(isShown ? 1 : 0)
                    .animation(
                        VMotion.resolved(VMotion.reactionBarItem, reduce: reduceMotion)
                            .delay(reduceMotion ? 0 : Double(index) * VMotion.reactionStagger),
                        value: isShown
                    )
            }
        }
        .padding(VSpace.xs)
        .background(.vRaised, in: .capsule)
        .onAppear { isShown = true }
    }
}

#Preview("Obsidian") {
    ReactionBar(selected: VImagePath.heart)
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ReactionBar(selected: VImagePath.heart)
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.light)
}
