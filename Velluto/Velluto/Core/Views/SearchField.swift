//
//  SearchField.swift
//  Velluto
//
//  Created by ahmed elhawary on 30/11/2026.
//
import SwiftUI
import VellutoKit

struct SearchField: View {
    @Binding var text: String
    let hint: LocalizedStringResource = Strings.search

    var body: some View {
        HStack(spacing: 0) {
            Image(systemName: VImagePath.search)
                .font(.system(size: 16))
                .foregroundStyle(.vTextSecondary)
                .padding(.horizontal, VSpace.s)

            TextField(
                text: $text,
                prompt: Text(hint, role: .subhead, tone: .secondary)
            ) {

            }
            .tint(.vAccent)

            Image(systemName: VImagePath.close)
                .font(.system(size: 14))
                .foregroundStyle(text.isEmpty ? .vTextSecondary : .vAccent)
                .padding(.horizontal, VSpace.s)
                .onTapGesture {
                    text = ""
                }
        }
        .frame(height: VSize.xl2)
        .background(
            .vRaised,
            in: .rect(cornerRadius: VRadius.field, style: .continuous)
        )
        .padding(.horizontal, VSpace.m)

    }
}
