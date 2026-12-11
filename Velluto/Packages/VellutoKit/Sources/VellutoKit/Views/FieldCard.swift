import SwiftUI

public struct FieldCard<Content: View>: View {
    let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(rows) { row in
                    row.padding(.all, VSpace.m)
                    if row.id != rows.last?.id {
                        Divider()
                    }
                }
            }
        }
        .background(.vSurface, in: .rect(cornerRadius: VRadius.group))
    }
}

#Preview("Obsidian") {
    FieldCard {
        TextField("Name", text: .constant(""))
        TextField("Username", text: .constant(""))
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    FieldCard {
        TextField("Name", text: .constant(""))
        TextField("Username", text: .constant(""))
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.light)
}
