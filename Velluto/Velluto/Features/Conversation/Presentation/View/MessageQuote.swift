//
//  MessageQuote.swift
//  Velluto
//
//  Created by ahmed elhawary on 16/12/2026.
//

import SwiftUI
import VellutoKit

struct MessageQuote: View {
    let quote: Quote
    let name: String?
    var isSent = false

    private var title: Text? {
        if quote.body == nil { return nil }
        if quote.isMine { return Text(Strings.you) }
        return name.map { Text(verbatim: $0) }
    }

    var body: some View {
        QuoteLine(
            title: title,
            text: quote.body.map { Text(verbatim: $0) } ?? Text(Strings.messageDeleted),
            isSent: isSent
        )
    }
}

#Preview("Obsidian") {
    VStack(alignment: .leading) {
        MessageQuote(quote: ConversationRoom.mock.messages[0].quote, name: "Elena Marchetti")
        MessageQuote(quote: .deleted, name: nil)
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    VStack(alignment: .leading) {
        MessageQuote(quote: ConversationRoom.mock.messages[0].quote, name: "Elena Marchetti")
        MessageQuote(quote: .deleted, name: nil)
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.light)
}
