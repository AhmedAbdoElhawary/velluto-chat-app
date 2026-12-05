import SwiftUI

public struct ChatBubble: View {
    let text: Text
    let isSent: Bool

    public init(_ text: String, isSent: Bool = false) {
        self.text = Text(text)
        self.isSent = isSent
    }

    public init( _ text: LocalizedStringResource, isSent: Bool = false) {
        self.text = Text(text)
        self.isSent = isSent

    }

    public var body: some View {
        AppText(text, tone: isSent ? .onAccent : .primary, lineLimit: nil)
            .padding(.vertical, VSpace.s)
            .padding(.horizontal, VSpace.m)
            .background(
                isSent ? .vAccent : .vReceived,
                in: .rect(cornerRadii: RectangleCornerRadii(
                    topLeading: VRadius.bubble,
                    bottomLeading: isSent ? VRadius.bubble : VRadius.bubbleTail,
                    bottomTrailing: isSent ? VRadius.bubbleTail : VRadius.bubble,
                    topTrailing: VRadius.bubble
                ))
            )
            .frame(maxWidth: .infinity, alignment: isSent ? .trailing : .leading)
    }
}
