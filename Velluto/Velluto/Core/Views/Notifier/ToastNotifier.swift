//
//  ToastNotifier.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import SwiftUI
import VellutoDomain
import VellutoKit

struct ToastModifier: ViewModifier {
    @Binding var error: AppError?
    @State private var shownCount = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message = error?.message {
                    AppText(message, lineLimit: nil)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, VSpace.xm).padding(.horizontal, VSpace.x20)
                        .background(.vRaised, in: .capsule)
                        .overlay { Capsule().strokeBorder(.vHairline, lineWidth: VSize.outline) }
                        .padding(.horizontal, VSpace.m).padding(.bottom, VSpace.s)
                        .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                        .task(id: error) {
                            try? await Task.sleep(for: VMotion.toastDismiss)
                            if !Task.isCancelled { error = nil }
                        }
                }
            }
            .onChange(of: error) { _, new in
                if new?.message != nil { shownCount += 1 }
            }
            .vHaptic(VHaptic.error, trigger: shownCount)
    }
}

extension View {
    func toast(_ error: Binding<AppError?>) -> some View {
        modifier(ToastModifier(error: error))
    }
}
