//
//  ToastNotifier.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import SwiftUI
import VellutoKit

struct LoadingIndicatorModifier: ViewModifier {
    var isLoading: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .blur(radius: isLoading ? 8 : 0)
            .disabled(isLoading)
            .overlay {
                if isLoading {
                    ProgressView()
                        .tint(.vTextPrimary)
                        .padding(VSpace.xxl)
                        .background(
                            .vRaised.opacity(0.2),
                            in: .rect(
                                cornerRadius: VRadius.card,
                                style: .continuous
                            )
                        )
                        .overlay {
                            RoundedRectangle(
                                cornerRadius: VRadius.card,
                                style: .continuous
                            ).strokeBorder(.vHairline.opacity(0.2), lineWidth: VSize.outline)
                        }
                        .transition(
                            reduceMotion
                                ? .opacity
                            : .scale(scale: 0.95).combined(with: .opacity)
                        )
                }
            }
            .animation(.smooth, value: isLoading)
    }
}

extension View {
    func loadingIndicator(_ isLoading: Bool) -> some View {
        modifier(LoadingIndicatorModifier(isLoading: isLoading))
    }
}

#Preview("Obsidian") {
    NavigationStack {
        Text("")
            .loadingIndicator(true)
    }
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        Text("")
            .loadingIndicator(true)
    }
    .preferredColorScheme(.light)
}
