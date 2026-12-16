//
//  ChatRoomPage.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//

import SwiftUI
import VellutoKit

struct ChatPage: View {
    @State var vm: ConversationViewModel
    @State private var highlightedID: Message.ID?
    @State private var isLifted = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isTyping: Bool
    
    private var highlighted: Message? {
        vm.room?.messages.first { $0.id == highlightedID }
    }
    
    private var infoRoute: HomeRoute? {
        guard let room = vm.room else { return nil }
        return room.chat.kind == .group
            ? .groupInfo(room.chat) : room.contacts.first.map(HomeRoute.contactInfo)
    }
    
    private func highlight(_ message: Message) {
        /// the last one could still be dropping
        guard highlightedID == nil else { return }
        highlightedID = message.id
        isTyping = false
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                if let room = vm.room {
                    if room.messages.isEmpty {
                        ChatRoomEmptyView()
                    } else {
                        Messages(
                            room: room,
                            highlightedID: highlightedID,
                            onLift: highlight
                        )
                    }
                } else {
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
            .scrollDismissesKeyboard(.immediately)
            .contentShape(.rect)
            .simultaneousGesture(TapGesture().onEnded { withAnimation{isTyping = false} })
            .toast($vm.toast)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                MessageField(text: $vm.draft, isTyping: $isTyping) { Task { await vm.send() } }
            }
            .overlayPreferenceValue(LiftedRowKey.self) { row in
                if let highlighted, let row {
                    GeometryReader { proxy in
                        LiftedMessage(
                            message: highlighted,
                            sender: vm.room?.sender(of: highlighted),
                            messagePadding: proxy.size.width / 4,
                            rowY: proxy[row].minY,
                            isLifted: $isLifted,
                            onReact: { reaction in
                                Task { await vm.react(to: highlighted, with: reaction) }
                            },
                            onDrop: { highlightedID = nil }
                        )
                    }
                }
            }
            .task { await vm.open() }
            .toolbar {
                /// faded not removed, an empty bar collapses and the list jumps
                ToolbarItem(placement: .principal) {
                    NavigationLink(value: infoRoute) {
                        ChatInfoBar(title: vm.title, imageURL: vm.imageURL)
                    }
                    .buttonStyle(.plain)
                    .opacity(isLifted ? 0 : 1)
                    .allowsHitTesting(!isLifted)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(isLifted)
            .background(.vBackground)
        }
    }
    
    private struct ChatInfoBar: View {
        let title: String
        let imageURL: URL?
        
        var body: some View {
            HStack {
                UserImage(size: .small, title: title, imageURL: imageURL)
                    .accessibilityHidden(true)
                AppText(verbatim: title, role: .headerName)
            }
            .padding(.vertical, VSpace.s)
            .padding(.leading, VSpace.m)
        }
    }
    
    private struct Messages: View {
        let room: ConversationRoom
        let highlightedID: Message.ID?
        let onLift: (Message) -> Void
        
        @State private var liftCount = 0
        
        private func startsDay(_ index: Int) -> Bool {
            guard index > 0 else { return true }
            return !Calendar.current.isDate(
                room.messages[index].createdAt,
                inSameDayAs: room.messages[index - 1].createdAt
            )
        }
        
        var body: some View {
            GeometryReader { proxy in
                ScrollView {
                    LazyVStack(spacing: VSpace.xs) {
                        ForEach(Array(room.messages.enumerated()), id: \.element.id) { index, message in
                            let showSepepratorDay = startsDay(index)

                            let isNotSimmialrSender = !showSepepratorDay && index != 0 && room.messages[index - 1].isMine != message.isMine
                            
                            if showSepepratorDay { MessageDate(date: message.createdAt) }
                            
                            if let event = message.event {
                                GroupEventRow(
                                    event: event,
                                    isMine: message.isMine,
                                    sender: room.sender(of: message)
                                )
                            } else {
                                SingleMessage(
                                    message: message,
                                    sender: room.sender(of: message),
                                    messagePadding: proxy.size.width / 4
                                )
                                .anchorPreference(key: LiftedRowKey.self, value: .bounds) {
                                    message.id == highlightedID ? $0 : nil
                                }
                                .opacity(message.id == highlightedID ? 0 : 1)
                                .padding(.top,isNotSimmialrSender ? VSpace.s : 0)
                                .padding(.bottom,message == room.messages.last ? VSpace.s : 0)
                                .onLongPressGesture(minimumDuration: 0.35) {
                                    liftCount += 1
                                    onLift(message)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, VSpace.m)
                }
                .defaultScrollAnchor(.bottom)
                .scrollDismissesKeyboard(.interactively)
            }
            .vHaptic(VHaptic.onLift, trigger: liftCount)
        }
    }
    
    private struct MessageDate: View {
        let date: Date
        
        private var text: Text {
            if Calendar.current.isDateInToday(date) { return Text(Strings.today) }
            if Calendar.current.isDateInYesterday(date) { return Text(Strings.yesterday) }
            return Text(date, format: .dateTime.day().month(.wide))
        }
        
        var body: some View {
            AppText(text, role: .caption)
                .textCase(.uppercase)
                .padding(.top, VSpace.xm)
        }
    }
    
    private struct GroupEventRow: View {
        let event: GroupEvent
        let isMine: Bool
        let sender: Contact?
        
        var body: some View {
            /// a new member has no name until the room reloads, and no name reads as me
            if isMine || sender != nil {
                AppText.caption(event.text(name: sender?.name.firstName), lineLimit: 2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, VSpace.s)
            }
        }
    }
    
    private struct SingleMessage: View {
        let message: Message
        let sender: Contact?
        let messagePadding: Double
        var maxLines: Int? = nil

        var body: some View {
            Group {
                let bubble = Bubble(message: message, maxLines: maxLines)

                if let sender {
                    GroupBubble(sender: sender) { bubble }
                } else {
                    bubble
                }
            }
            .padding(message.isMine ? .leading : .trailing, messagePadding)
        }
    }

    private struct LiftedRowKey: PreferenceKey {
        static let defaultValue: Anchor<CGRect>? = nil

        static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
            value = value ?? nextValue()
        }
    }

    private struct LiftedMessage: View {
        let message: Message
        let sender: Contact?
        let messagePadding: Double
        let rowY: CGFloat
        @Binding var isLifted: Bool
        let onReact: (Reaction?) -> Void
        let onDrop: () -> Void

        @State private var isPicking = false
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        private var isPlaced: Bool { isLifted || reduceMotion }
        private var lift: Animation { VMotion.resolved(VMotion.lift, reduce: reduceMotion) }

        private func drop() {
            withAnimation(lift) { isLifted = false } completion: { onDrop() }
        }

        private func pick(_ picked: Reactions?) {
            isPicking = false
            onReact(picked.map { Reaction(rawValue: $0.rawValue) })
            drop()
        }

        var body: some View {
            ZStack {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .overlay { Color.vBackground.opacity(0.7) }
                    .ignoresSafeArea()
                    .opacity(isLifted ? 1 : 0)
                    .onTapGesture(perform: drop)

                LiftLayout(rowY: rowY, gap: VSpace.s, isPlaced: isPlaced) {
                    ReactionBar(
                        reactions: message.myReaction?.icon,
                        customLabel: Strings.messageCustomReaction,
                        onSelectReaction: pick
                    ) {
                        isPicking = true
                    }
                    .fixedSize()
                    .opacity(isLifted ? 1 : 0)
                    .frame(maxWidth: .infinity, alignment: message.isMine ? .trailing : .leading)

                    SingleMessage(
                        message: message,
                        sender: sender,
                        messagePadding: messagePadding,
                        maxLines: isPlaced ? 10 : nil
                    )
                    .scaleEffect(isPlaced ? VMotion.liftScale : 1, anchor: message.isMine ? .trailing : .leading)

                    DropMenuOfHighlightedMessage()
                        .padding(message.isMine ? .leading : .trailing, messagePadding)
                        .scaleEffect(isPlaced ? 1 : VMotion.reactionStartScale, anchor: message.isMine ? .topTrailing : .topLeading)
                        .opacity(isLifted ? 1 : 0)
                }
                .padding(.horizontal, VSpace.m)
            }
            .onAppear { withAnimation(lift) { isLifted = true } }
            .vHaptic(VHaptic.onReactionPick, trigger: message.myReaction)
            .sheet(isPresented: $isPicking) {
                ReactionPickerSheet(selected: message.myReaction?.icon, onPick: pick)
            }
        }
    }

    private struct LiftLayout: Layout {
        let rowY: CGFloat
        let gap: CGFloat
        let isPlaced: Bool

        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            proposal.replacingUnspecifiedDimensions()
        }

        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            let width = ProposedViewSize(width: bounds.width, height: nil)
            let heights = subviews.map { $0.sizeThatFits(width).height + gap }
            let lowest = bounds.height - heights[1] - heights[2]
            let y = isPlaced ? max(heights[0], min(rowY, lowest)) : rowY

            var top = bounds.minY + y - heights[0]
            for (subview, height) in zip(subviews, heights) {
                subview.place(at: CGPoint(x: bounds.minX, y: top), proposal: width)
                top += height
            }
        }
    }
    
    private struct GroupBubble<Content: View>: View {
        let sender: Contact
        @ViewBuilder let bubble: Content
        
        var body: some View {
            HStack(alignment: .bottom) {
                UserImage(size: .verySmall, title: sender.name, imageURL: sender.imageSource)
                    .padding(.bottom, VSpace.m)
                
                VStack(alignment: .leading, spacing: VSpace.xs) {
                    AppText(verbatim: sender.name, role: .button, tone: .secondary)
                    bubble
                }
            }
        }
    }
    
    private struct Bubble: View {
        let message: Message
        let maxLines: Int?
        
        var body: some View {
            ChatBubble(message.body ?? "", isSent: message.isMine, maxLines: maxLines)
                .padding(message.isMine ? .leading : .trailing, VSpace.s)
                .overlay(
                    alignment: message.isMine ? .bottomLeading : .bottomTrailing
                ) {
                    if !message.reactions.isEmpty {
                        ReactionPill(reactions: message.reactions)
                    }
                }
                .frame(maxWidth: .infinity, alignment: message.isMine ? .trailing : .leading)
        }
    }
    
    private struct ReactionPill: View {
        let reactions: [Reaction]
        
        /// a custom one can be any icon, so in a group the pill could grow past the bubble
        private var shown: ArraySlice<Reaction> {
            Set(reactions).sorted { $0.rawValue < $1.rawValue }.prefix(3)
        }
        
        var body: some View {
            HStack(spacing: VSpace.xs) {
                ForEach(shown, id: \.self) { reaction in
                    Image(systemName: reaction.icon.imagePath)
                        .font(.system(size: VSize.xm))
                }
                if reactions.count > 1 {
                    AppText(Text(reactions.count, format: .number), role: .caption)
                        .monospacedDigit()
                }
            }
            .fixedSize()
            .padding(.vertical, VSpace.xs)
            .padding(.horizontal, VSpace.xm)
            .background(.vRaised, in: .capsule)
            .padding(VSpace.xxs)
            .background(.vBackground, in: .capsule)
        }
    }
    
    private struct MessageField: View {
        @Binding var text: String
        let isTyping: FocusState<Bool>.Binding
        let onSend: () -> Void
        @Environment(\.layoutDirection) private var layoutDirection

        var body: some View {
            HStack(alignment: .bottom, spacing: 0) {
                TextField(
                    text: $text,
                    prompt: Text(Strings.message, role: .subhead, tone: .secondary),
                    axis: .vertical
                ) {
                    Text(Strings.message)
                }
                .focused(isTyping)
                .lineLimit(1...5)
                .tint(.vAccent)
                .padding(.horizontal, VSpace.m)
                .padding(.vertical, VSpace.s)
                .frame(minHeight: VSize.xl2)
                .background(
                    .vSurface,
                    in: .rect(cornerRadius: VRadius.bubble, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.bubble, style: .continuous)
                        .stroke(.vRaised, lineWidth: VSize.outline)
                }
                .padding(.leading, VSpace.m)
                
                Button {
                    onSend()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(text.isEmpty ? .vRaised : .vTextPrimary)
                        .rotationEffect(.degrees(layoutDirection == .rightToLeft ? 135 : 45))
                        .frame(width: VSize.xl2, height: VSize.xl2)
                }
                .disabled(text.isEmpty)
                .accessibilityLabel(Text(Strings.messageSend))
                .padding(.trailing, VSpace.s)
            }
            .padding(.vertical, VSpace.xs)
            .overlay(alignment: .top){
                Rectangle()
                    .fill(.vSurface)
                    .frame(height: 1)
            }
            .background(.vBackground)
        }
    }
    
    private struct DropMenuOfHighlightedMessage: View {
        var body: some View {
            VStack(spacing: 0) {
                PopupInstructionRow(
                    message: Strings.messageReply,
                    iconName: "arrowshape.turn.up.left"
                )
                Divider()
                
                PopupInstructionRow(message: Strings.messageCopy, iconName: "doc.on.doc")
                Divider()
                
                PopupInstructionRow(message: Strings.messageStar, iconName: "star")
                Divider()
                
                PopupInstructionRow(
                    message: Strings.messageReport,
                    iconName: "exclamationmark.triangle"
                )
                Divider()
                
                PopupInstructionRow(message: Strings.messageDelete, iconName: "trash")
            }
            .background(.vRaised, in: .rect(cornerRadius: VRadius.button, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: VRadius.button, style: .continuous)
                    .stroke(.vHairline, lineWidth: VSize.outline)
            }
        }
    }
    
    private struct PopupInstructionRow: View {
        let message: LocalizedStringResource
        let iconName: String
        
        var body: some View {
            Button {
                
            } label: {
                HStack {
                    AppText.message(message)
                    Spacer()
                    Image(systemName: iconName)
                        .foregroundStyle(.vTextPrimary)
                }
                .padding(.horizontal, VSpace.m)
                .padding(.vertical, VSpace.xm)
            }
        }
    }
}

private extension Reaction {
    var icon: Reactions { Reactions(rawValue: rawValue) }
}

#Preview("Obsidian") {
    NavigationStack {
        ChatPage(vm: .preview(.mock))
    }
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        ChatPage(vm: .preview(.mock))
    }
    .preferredColorScheme(.light)
}

#Preview("Group") {
    NavigationStack {
        ChatPage(vm: .preview(.mockGroup))
    }
    .preferredColorScheme(.dark)
}
