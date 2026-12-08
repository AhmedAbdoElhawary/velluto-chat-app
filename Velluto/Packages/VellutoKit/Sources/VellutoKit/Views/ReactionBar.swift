import SwiftUI

public enum Reactions: CaseIterable {
    case heart, thumbsUp, smile, flame, exclamation, question

    public var imagePath: String {
        switch self {
        case .heart: VImagePath.heart
        case .thumbsUp: VImagePath.thumbsUp
        case .smile: VImagePath.smile
        case .flame: VImagePath.flame
        case .exclamation: VImagePath.exclamation
        case .question: VImagePath.question
        }
    }
}

public struct ReactionBar: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false
    @State var reactions: Reactions?
    @ViewBuilder var onSelectReaction: (Reactions?) -> Void
    
    public init(reactions: Reactions? = nil, onSelectReaction:@escaping (Reactions?) -> Void = {_ in}) {
        self.reactions = reactions
        self.onSelectReaction = onSelectReaction
    }

    public var body: some View {
        HStack(spacing: VSpace.xs) {
            ForEach(Array(Reactions.allCases.enumerated()), id: \.element) { index, reaction in
                Button{
                    reactions = reaction
                    onSelectReaction(reactions)
                } label: {
                    Image(systemName: reaction.imagePath)
                        .font(.system(size: VSize.m, weight: .medium))
                        .foregroundStyle(reaction.imagePath == reactions?.imagePath ? .vOnAccent : .vTextPrimary)
                        .frame(width: VSize.xl2, height: VSize.xl2)
                        .background(reaction.imagePath == reactions?.imagePath ? .vAccent : .clear, in: .circle)
                        .scaleEffect(isShown || reduceMotion ? 1 : VMotion.reactionStartScale)
                        .opacity(isShown ? 1 : 0)
                        .animation(
                            VMotion.resolved(VMotion.reactionBarItem, reduce: reduceMotion)
                                .delay(reduceMotion ? 0 : Double(index) * VMotion.reactionStagger),
                            value: isShown
                        )
                }
            }
        }
        .padding(VSpace.s)
        .background(.vRaised, in: .capsule)
        .onAppear { isShown = true }
    }
}

#Preview("Obsidian") {
    ReactionBar(reactions: .heart)
    { reac in
        
    }
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ReactionBar(reactions: .heart)
    { reac in
        
    }
    .preferredColorScheme(.light)
}
