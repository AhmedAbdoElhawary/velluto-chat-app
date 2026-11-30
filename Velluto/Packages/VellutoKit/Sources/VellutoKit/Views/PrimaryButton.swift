//
//  PrimaryButton.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//
import SwiftUI

public struct PrimaryButton: View {
    let label: LocalizedStringResource
    let icon: String?
    let enable: Bool
    let onTap: () -> Void
    public init(
        label: LocalizedStringResource,
        icon: String? = nil,
        enable: Bool = true,
        onTap: @escaping () -> Void
    ) {
        self.label = label
        self.icon = icon
        self.enable = enable
        self.onTap = onTap
    }
    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: VSpace.s) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: VSize.m, weight: .semibold))
                        .foregroundStyle(enable ? .vOnAccent : .vTextSecondary)
                }
                AppText.button(label, tone: enable ? nil : .secondary)
                    .contentTransition(.opacity)
            }
            .frame(maxWidth: .infinity)
            .padding(.all, VSpace.m)
            .background(
                enable ? .vAccent : .vRaised,
                in: .rect(cornerRadius: VRadius.button)
            )
        }
        .buttonStyle(.plain)
        .disabled(!enable)
    }
}
