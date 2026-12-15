import SwiftUI

public struct Reactions: Hashable {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }

    public static let heart = Reactions(rawValue: "heart")
    public static let thumbsUp = Reactions(rawValue: "thumbsUp")
    public static let smile = Reactions(rawValue: "smile")
    public static let flame = Reactions(rawValue: "flame")
    public static let exclamation = Reactions(rawValue: "exclamation")
    public static let question = Reactions(rawValue: "question")

    public static let main: [Reactions] = [.heart, .thumbsUp, .smile, .flame, .exclamation, .question]
    public static let custom: [Reactions] = VImagePath.customReactions.map { Reactions(rawValue: $0) }

    public var imagePath: String {
        switch self {
        case .heart: VImagePath.heart
        case .thumbsUp: VImagePath.thumbsUp
        case .smile: VImagePath.smile
        case .flame: VImagePath.flame
        case .exclamation: VImagePath.exclamation
        case .question: VImagePath.question
        /// a custom one is saved by its icon name
        default: rawValue
        }
    }
}

public struct ReactionButton: View {
    let imagePath: String
    let isSelected: Bool
    let action: () -> Void

    public init(imagePath: String, isSelected: Bool, action: @escaping () -> Void) {
        self.imagePath = imagePath
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: imagePath)
                .font(.system(size: VSize.m, weight: .medium))
                .foregroundStyle(isSelected ? .vOnAccent : .vTextPrimary)
                .frame(width: VSize.xl2, height: VSize.xl2)
                .background(isSelected ? .vAccent : .clear, in: .circle)
        }
    }
}

public struct ReactionBar: View {
    @State private var isShown = false
    @State var reactions: Reactions?
    let customLabel: LocalizedStringResource?
    let onSelectReaction: (Reactions?) -> Void
    let onCustom: () -> Void
    
    /// the custom button shows only when it has a label
    public init(
        reactions: Reactions? = nil,
        customLabel: LocalizedStringResource? = nil,
        onSelectReaction: @escaping (Reactions?) -> Void = { _ in },
        onCustom: @escaping () -> Void = {}
    ) {
        self.reactions = reactions
        self.customLabel = customLabel
        self.onSelectReaction = onSelectReaction
        self.onCustom = onCustom
    }

    private var custom: Reactions? {
        reactions.flatMap { Reactions.main.contains($0) ? nil : $0 }
    }

    public var body: some View {
        HStack(spacing: VSpace.xs) {
            ForEach(Array(Reactions.main.enumerated()), id: \.element) { index, reaction in
                ReactionButton(imagePath: reaction.imagePath, isSelected: reaction == reactions) {
                    reactions = reactions == reaction ? nil : reaction
                    onSelectReaction(reactions)
                }
                .modifier(StaggerIn(index: index, isShown: isShown))
            }
            if let customLabel {
                ReactionButton(
                    imagePath: custom?.imagePath ?? VImagePath.plus,
                    isSelected: custom != nil,
                    action: onCustom
                )
                .accessibilityLabel(Text(customLabel))
                .modifier(StaggerIn(index: Reactions.main.count, isShown: isShown))
            }
        }
        .padding(VSpace.s)
        .background(.vRaised, in: .capsule)
        .onAppear { isShown = true }
    }
}

private struct StaggerIn: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let index: Int
    let isShown: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(isShown || reduceMotion ? 1 : VMotion.reactionStartScale)
            .opacity(isShown ? 1 : 0)
            .animation(
                VMotion.resolved(VMotion.reactionBarItem, reduce: reduceMotion)
                    .delay(reduceMotion ? 0 : Double(index) * VMotion.reactionStagger),
                value: isShown
            )
    }
}

#Preview("Obsidian") {
    VStack {
        ReactionBar(reactions: .heart)
        ReactionBar(reactions: .custom[0], customLabel: "Custom")
    }
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    VStack {
        ReactionBar(reactions: .heart)
        ReactionBar(reactions: .custom[0], customLabel: "Custom")
    }
    .preferredColorScheme(.light)
}
