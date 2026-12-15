//
//  BlockedUsers.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

private enum AppTheme: CaseIterable {
    case obsidian, pearl, automatic

    var title: LocalizedStringResource {
        switch self {
        case .obsidian: Strings.themeObsidian
        case .pearl: Strings.themePearl
        case .automatic: Strings.themeAutomatic
        }
    }

    /// nil follows the system, same value `.preferredColorScheme` takes
    var scheme: ColorScheme? {
        switch self {
        case .obsidian: .dark
        case .pearl: .light
        case .automatic: nil
        }
    }
}

private enum AppIcon: CaseIterable {
    case obsidian, pearl, graphite

    var title: LocalizedStringResource {
        switch self {
        case .obsidian: Strings.themeObsidian
        case .pearl: Strings.themePearl
        case .graphite: Strings.appIconGraphite
        }
    }
}

struct ThemePage: View {
    @State private var theme: AppTheme = .automatic
    @State private var textSize: Double = 3
    @State private var icon: AppIcon = .obsidian

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpace.xl) {
                AppearanceSection(title: Strings.appearanceTheme) {
                    HStack(spacing: VSpace.x24) {
                        ForEach(AppTheme.allCases, id: \.self) { item in
                            Button {
                                theme = item
                            } label: {
                                ThemeCard(theme: item, isSelected: item == theme)
                            }
                        }
                    }
                }

                AppearanceSection(title: Strings.appearanceTextSize) {
                    VStack(spacing: VSpace.m) {
                        ChatBubble(Strings.appearanceSample)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .dynamicTypeSize(DynamicTypeSize.allCases[Int(textSize)])

                        Slider(value: $textSize, in: 0...6, step: 1) {
                            Text(Strings.appearanceTextSize)
                        } minimumValueLabel: {
                            AppText(verbatim: "A", role: .caption, tone: .primary)
                        } maximumValueLabel: {
                            AppText(verbatim: "A", role: .headline)
                        }
                        .tint(.vAccent)
                    }
                }

                AppearanceSection(title: Strings.appearanceAppIcon) {
                    HStack(spacing: VSpace.m) {
                        ForEach(AppIcon.allCases, id: \.self) { item in
                            Button {
                                icon = item
                            } label: {
                                AppIconTile(icon: item, isSelected: item == icon)
                            }
                        }
                    }
                }

                AppText(Strings.appearanceFooter, role: .footnote, lineLimit: nil)
                    .padding(.horizontal, VSpace.m)
            }
            .padding(.all, VSpace.m)
        }
        .buttonStyle(.plain)
        .background(.vBackground)
        .navigationTitle(Text(Strings.settingsAppearance))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                AppText.headerName(Strings.settingsAppearance)
            }
        }
        .preferredColorScheme(theme.scheme)
    }
}

private struct AppearanceSection<Content: View>: View {
    let title: LocalizedStringResource
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.s) {
            AppText.footnote(title)
                .textCase(.uppercase)
                .padding(.horizontal, VSpace.m)

            content
                .padding(.all, VSpace.m)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.vSurface, in: .rect(cornerRadius: VRadius.group, style: .continuous))
        }
    }
}

private struct ThemeCard: View {
    let theme: AppTheme
    let isSelected: Bool

    var body: some View {
        VStack(spacing: VSpace.s) {
            ThemePreview(scheme: theme.scheme)
                .frame(height: VSize.themeCard)
                .clipShape(.rect(cornerRadius: VRadius.field, style: .continuous))
                .padding(.all, 5)
            
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.card, style: .continuous)
                        .strokeBorder(isSelected ? Color.vAccent : .clear, lineWidth: VSize.selectedOutline)
                    
                }

            AppText.message(theme.title)
                .fontWeight(isSelected ? .semibold : .regular)

            Image(systemName: isSelected ? VImagePath.checkCircle : VImagePath.circle)
                .font(.title3)
                .foregroundStyle(isSelected ? .vAccent : .vTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ThemePreview: View {
    let scheme: ColorScheme?

    var body: some View {
        if let scheme {
            ThemeSample()
                .environment(\.colorScheme, scheme)
        } else {
            HStack(spacing: 0) {
                Color.vBackground.environment(\.colorScheme, .dark)
                Color.vBackground.environment(\.colorScheme, .light)
            }
        }
    }
}

/// a tiny chat drawn in the card's own scheme, not the app's
private struct ThemeSample: View {
    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.s) {
            Capsule()
                .fill(.vTextPrimary)
                .frame(width: VSize.xl2, height: VSize.xs)

            Capsule()
                .fill(.vRaised)
                .frame(width: VSize.xl, height: VSize.xm)

            Capsule()
                .fill(.vAccent)
                .frame(width: VSize.xl2, height: VSize.xm)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Capsule()
                .fill(.vRaised)
                .frame(width: VSize.xl, height: VSize.xm)

            Spacer()
        }
        .padding(.all, VSpace.xm)
        .background(.vBackground)
    }
}

private struct AppIconTile: View {
    let icon: AppIcon
    let isSelected: Bool

    var body: some View {
        VStack(spacing: VSpace.s) {
            AppText(verbatim: "V", role: .display, tone: icon == .graphite ? .secondary : .primary)
                .frame(width: VSize.appIcon-5, height: VSize.appIcon-5)
                .background(
                    icon == .graphite ? .vRaised : .vBackground,
                    in: .rect(cornerRadius: VRadius.x8, style: .continuous)
                )
                .padding(.all, 5)

                .environment(\.colorScheme, icon == .pearl ? .light : .dark)
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.appIcon, style: .continuous)
                        .strokeBorder(isSelected ? Color.vAccent : .clear, lineWidth: VSize.selectedOutline)
                }
//                .accessibilityHidden(true)

            AppText.footnote(icon.title, tone: isSelected ? .primary : nil)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview("Obsidian") {
    NavigationStack {
        ThemePage()
    }
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        ThemePage()
    }
    .preferredColorScheme(.light)
}
