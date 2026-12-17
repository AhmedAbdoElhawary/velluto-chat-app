import SwiftUI

public struct ChatBubble<Header: View>: View {
    let text: Text
    let isSent: Bool
    let maxLines: Int?
    let header: Header

    public init(
        _ text: String,
        isSent: Bool = false,
        maxLines: Int? = nil,
        @ViewBuilder header: () -> Header = { EmptyView() }
    ) {
        self.text = Text(text)
        self.isSent = isSent
        self.maxLines = maxLines
        self.header = header()
    }

    public init(
        _ text: LocalizedStringResource,
        isSent: Bool = false,
        maxLines: Int? = nil,
        @ViewBuilder header: () -> Header = { EmptyView() }
    ) {
        self.text = Text(text)
        self.isSent = isSent
        self.maxLines = maxLines
        self.header = header()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xs) {
            header
            AppText(text, tone: isSent ? .onAccent : .primary, lineLimit: maxLines)
        }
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
    }
}
