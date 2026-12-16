//
//  PasswordField.swift
//  Velluto
//
//  Created by ahmed elhawary on 10/12/2026.
//
import SwiftUI
import VellutoKit

struct PasswordField: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    let isNew: Bool
    var prompt = Strings.fieldPassword
    @State private var isShown = false

    var body: some View {
        HStack(spacing: VSpace.s) {
            Group {
                if isShown {
                    TextField(text: $text, prompt: Text(prompt, role: .subhead)) {
                    }
                } else {
                    SecureField(text: $text, prompt: Text(prompt, role: .subhead)) {
                    }
                }
            }
            .focused(isFocused)
            .textContentType(isNew ? .newPassword : .password)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .tint(.vAccent)

            Button {
                let wasFocused = isFocused.wrappedValue
                isShown.toggle()
                /// the swap removes the focused field, so focus has to move to the new one
                if wasFocused {
                    Task { isFocused.wrappedValue = true }
                }
            } label: {
                Image(systemName: isShown ? VImagePath.eyeSlash : VImagePath.eye)
                    .font(.system(size: VSize.mx))
                    .foregroundStyle(.vTextPrimary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(isShown ? Strings.passwordHide : Strings.passwordShow))
        }
    }
}
