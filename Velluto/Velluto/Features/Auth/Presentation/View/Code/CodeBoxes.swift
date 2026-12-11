//
//  CodeBoxes.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import SwiftUI
import VellutoKit

struct CodeBoxes: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var code: String = ""
    @FocusState private var isFocused: Bool
    let wrongAttempts: Int
    let onComplete: (String) -> Void

    private let codeLength = 6

    var body: some View {

        HStack(spacing: VSpace.s) {
            ForEach(0..<codeLength, id: \.self) { index in
                CodeBox(
                    digit: digit(at: index),
                    isActive: isFocused && index == code.count
                )
            }
        }
        .onAppear { isFocused = true }
        .accessibilityHidden(true)
        .contentShape(.rect)
        .onTapGesture { isFocused = true }
        .overlay {
            TextField(text: $code) {
            }
            .keyboardType(.numberPad)
            .textContentType(.oneTimeCode)
            .focused($isFocused)
            .foregroundStyle(.clear)
            .tint(.clear)
            .accessibilityLabel(Text(Strings.codeLabel))
        }

        .environment(\.layoutDirection, .leftToRight)
        .keyframeAnimator(initialValue: CGFloat.zero, trigger: wrongAttempts) {
            [reduceMotion] content, offset in
            content.offset(x: reduceMotion ? 0 : offset)
        } keyframes: { _ in
            KeyframeTrack {
                LinearKeyframe(VMotion.shakeOffset, duration: VMotion.shakeStep)
                LinearKeyframe(
                    -VMotion.shakeOffset,
                    duration: VMotion.shakeStep * 2
                )
                LinearKeyframe(
                    VMotion.shakeOffset / 2,
                    duration: VMotion.shakeStep * 2
                )
                LinearKeyframe(0, duration: VMotion.shakeStep)
            }
        }
        .vHaptic(VHaptic.onWrongCode, trigger: wrongAttempts)
        .onChange(of: wrongAttempts) {
            code = ""
            /// with reduce motion the shake is gone, and voiceover never sees it
            AccessibilityNotification.Announcement(String(localized: Strings.codeWrong)).post()
        }
        .onChange(of: code) { _, new in
            let digits = new.compactMap(\.wholeNumberValue).prefix(codeLength)
                .map { String($0) }.joined()
            if digits != new {
                code = digits
                return
            }
            if digits.count == codeLength {
                onComplete(digits)
            }
        }
    }

    private func digit(at index: Int) -> String? {
        index < code.count ? String(Array(code)[index]) : nil
    }
}

private struct CodeBox: View {
    let digit: String?
    let isActive: Bool

    var body: some View {
        ZStack {
            if let digit {
                AppText(verbatim: digit, role: .code)
            } else if isActive {
                Capsule()
                    .fill(.vAccent)
                    .frame(width: VSize.caretWidth, height: VSize.caretHeight)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: VSize.codeBox)
        .background(
            .vSurface,
            in: .rect(cornerRadius: VRadius.field, style: .continuous)
        )
        .overlay {
            if isActive {
                RoundedRectangle(
                    cornerRadius: VRadius.field,
                    style: .continuous
                )
                .strokeBorder(.vAccent, lineWidth: VSize.outline)
            }
        }
    }
}

#Preview("Wrong code") {
    @Previewable @State var wrongAttempts = 0
    VStack(spacing: VSpace.xl) {
        CodeBoxes(wrongAttempts: wrongAttempts) { _ in }
        Button("Wrong code") { wrongAttempts += 1 }
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.dark)
}
