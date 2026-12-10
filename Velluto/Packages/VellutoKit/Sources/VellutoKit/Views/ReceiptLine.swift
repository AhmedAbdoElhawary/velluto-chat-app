import SwiftUI

public struct ReceiptLine: View {
    let label: LocalizedStringResource

    public init(_ label: LocalizedStringResource) {
        self.label = label
    }

    public var body: some View {
        HStack(spacing: VSpace.xs) {
            AppText(label, role: .receipt)
            Circle()
                .fill(.vAccent)
                .frame(width: VSize.receiptDot, height: VSize.receiptDot)
        }
    }
}

#Preview("Obsidian") {
    ReceiptLine("Read")
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ReceiptLine("Read")
        .padding()
        .background(.vBackground)
        .preferredColorScheme(.light)
}
