import SwiftUI

public struct AppText: View {
    let text: Text
    let role: TextRole
    let tone: TextTone
    let lineLimit: Int?
    public init(
        _ text: Text,
        role: TextRole = .message,
        tone: TextTone? = nil,
        lineLimit: Int? = 1
    ) {
        self.text = text
        self.role = role
        self.tone = tone ?? role.tone
        self.lineLimit = lineLimit
    }
    public init(
        _ text: LocalizedStringResource,
        role: TextRole = .message,
        tone: TextTone? = nil,
        lineLimit: Int? = 1
    ) {
        self.text = Text(text)
        self.role = role
        self.tone = tone ?? role.tone
        self.lineLimit = lineLimit
    }

    /// for runtime values like code digits and timers, they have no key to translate
    public init(
        verbatim text: String,
        role: TextRole = .message,
        tone: TextTone? = nil,
        lineLimit: Int? = 1
    ) {
        self.text = Text(verbatim: text)
        self.role = role
        self.tone = tone ?? role.tone
        self.lineLimit = lineLimit

    }

    /// a markdown link in the string only turns tappable through AttributedString
    public init(
        markdown text: LocalizedStringResource,
        role: TextRole = .message,
        tone: TextTone? = nil,
        lineLimit: Int? = nil
    ) {
        self.text = Text(AttributedString(localized: text))
        self.role = role
        self.tone = tone ?? role.tone
        self.lineLimit = lineLimit
    }

    public var body: some View {
        text
            .font(role.font)
            .tracking(role.tracking)
            .foregroundStyle(tone.color)
            .lineLimit(lineLimit)
    }
}
extension Text {
    public init(
        _ text: LocalizedStringResource,
        role: TextRole,
        tone: TextTone? = nil
    ) {
        self = Text(text)
            .font(role.font)
            .tracking(role.tracking)
            .foregroundStyle((tone ?? role.tone).color)
    }
}
extension AppText {
    public static func largeTitle(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .largeTitle, tone: tone) }
    public static func boldDisplay(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .boldDisplay, tone: tone) }
    public static func display(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil,
        lineLimit: Int? = 1
    ) -> AppText { AppText(text, role: .display, tone: tone, lineLimit: lineLimit) }
    public static func storyCaption(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .storyCaption, tone: tone) }
    public static func headerName(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .headerName, tone: tone) }
    public static func subName(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .subName, tone: tone) }
    public static func wordmark(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .wordmark, tone: tone) }
    public static func headline(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .headline, tone: tone) }
    public static func subHeadline(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .subHeadline, tone: tone) }
    public static func message(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil,
        lineLimit: Int? = 1
    ) -> AppText { AppText(text, role: .message, tone: tone, lineLimit: lineLimit) }
    public static func subhead(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil,
        lineLimit: Int? = 1
    ) -> AppText { AppText(text, role: .subhead, tone: tone, lineLimit: lineLimit) }
    public static func footnote(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .footnote, tone: tone) }
    public static func caption(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil,
        lineLimit: Int? = 1
    ) -> AppText { AppText(text, role: .caption, tone: tone, lineLimit: lineLimit) }
    public static func button(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .button, tone: tone) }
    public static func timestamp(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .timestamp, tone: tone) }
    public static func timer(
        _ text: LocalizedStringResource,
        tone: TextTone? = nil
    ) -> AppText { AppText(text, role: .timer, tone: tone) }
}

public enum TextRole: CaseIterable {
    case largeTitle, boldDisplay, display, storyCaption, headerName, subName,
        wordmark
    case headline,subHeadline, message, subhead, footnote, caption, button
    case timestamp, receipt, timer, code

    var font: Font {
        switch self {
        case .largeTitle:
            Font.system(.largeTitle, design: .serif, weight: .medium)
        case .boldDisplay:
            Font.system(.title, design: .serif, weight: .semibold)
        case .display: Font.system(.title, design: .serif)
        case .storyCaption: Font.system(.title2, design: .serif)
        case .headerName: Font.system(.headline, design: .serif)
        case .subName: Font.system(.caption, design: .serif)
        case .wordmark: Font.system(.footnote, design: .serif)

        case .headline: Font.system(.headline)
        case .subHeadline: Font.system(.callout, weight: .semibold)
        case .message: Font.system(.callout)
        case .subhead: Font.system(.subheadline)
        case .footnote: Font.system(.footnote)
        case .caption: Font.system(.caption2)
        case .button: Font.system(.footnote, weight: .semibold)

        case .timestamp: Font.system(.caption, design: .monospaced)
        case .receipt: Font.system(.caption2, design: .monospaced)
        case .timer: Font.system(.body, design: .monospaced)
        case .code: Font.system(.title, design: .monospaced)
        }
    }
    // no need to be public and any one change it
    internal var tracking: CGFloat {
        switch self {
        case .largeTitle: -0.4
        case .display: -0.3
        case .wordmark: 6
        case .caption: 0.3
        case .timer: 1
        default: 0
        }
    }

    var tone: TextTone {
        switch self {

        case .wordmark, .subhead, .footnote, .caption, .timestamp, .receipt: .secondary
        case .button: .onAccent
        default: .primary
        }
    }
}

// todo: remove this you dn't need it
public enum TextTone {
    case primary, secondary, accent, onAccent, error

    var color: Color {
        switch self {
        case .error: .vError
        case .primary: .vTextPrimary
        case .secondary: .vTextSecondary
        case .accent: .vAccent
        case .onAccent: .vOnAccent
        }
    }
}

#Preview("Obsidian") {
    VStack(alignment: .leading) {
        ForEach(TextRole.allCases, id: \.self) { role in
            AppText("Conversations, Main.", role: role)
        }
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    VStack(alignment: .leading) {
        ForEach(TextRole.allCases, id: \.self) { role in
            AppText("Conversations, Main.", role: role)
        }
    }
    .padding()
    .background(.vBackground)
    .preferredColorScheme(.light)
}
