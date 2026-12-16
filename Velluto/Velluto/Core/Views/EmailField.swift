//
//  EmailField.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//
import SwiftUI
import VellutoKit

struct EmailField: View {
    @Binding var text: String
    var prompt = Strings.fieldEmail

    var body: some View {
        TextField(
            text: $text,
            prompt: Text(prompt, role: .subhead)
        ) {
        }
        .keyboardType(.emailAddress)
        .textContentType(.emailAddress)
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        .tint(.vAccent)
    }
}
