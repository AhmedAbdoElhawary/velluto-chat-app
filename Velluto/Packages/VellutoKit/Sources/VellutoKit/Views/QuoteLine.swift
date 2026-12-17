import SwiftUI

/// the message a reply points at, inside the bubble and above the composer
public struct QuoteLine: View {
    let title: Text?
    let text: Text
    let isSent: Bool

    public init(title: Text?, text: Text, isSent: Bool = false) {
        self.title = title
        self.text = text
        self.isSent = isSent
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xxs) {
            if let title {
                AppText(title, role: .button, tone: isSent ? .onAccent : .primary)
            }
            AppText(text, role: .footnote, tone: isSent ? .onAccent : .secondary)
        }
        .padding(.leading, VSpace.s)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(isSent ? .vOnAccent : .vAccent)
                .frame(width: VSize.quoteBar)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Obsidian") {
    QuoteLine(title: Text(verbatim: "Elena"), text: Text(verbatim: "Thursday works."))
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    QuoteLine(title: Text(verbatim: "Elena"), text: Text(verbatim: "Thursday works."))
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.light)
}
