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
    @State private var forwarding: Message?
    @State private var reporting: Message?
    @State private var deleting: Message?
    @Environment(AppRouter.self) private var router
    @Environment(ChatViewModel.self) private var chats
    @Environment(BlockViewModel.self) private var blocks
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isTyping: Bool
    
    private var highlighted: Message? {
        vm.room?.messages.first { $0.id == highlightedID && !$0.isDeleted }
    }
    
    private var infoRoute: HomeRoute? {
        guard let room = vm.room else { return nil }
        return room.chat.kind == .group
            ? .groupInfo(room.chat) : room.contacts.first.map { .contactInfo($0, chat: room.chat) }
    }
    
    /// a block only changes the direct chat
    private var blocked: Contact? {
        guard let room = vm.room, room.chat.kind == .direct else { return nil }
        return room.contacts.first.flatMap { blocks.isBlocked($0) ? $0 : nil }
    }
    
    private func highlight(_ message: Message) {
        /// the last one could still be dropping
        guard highlightedID == nil else { return }
        highlightedID = message.id
        isTyping = false
    }
    
    private func compose(_ change: () -> Void) {
        withAnimation(VMotion.resolved(VMotion.standard, reduce: reduceMotion), change)
    }
    
    private func reply(to message: Message) {
        guard blocked == nil else { return }
        compose { vm.startReply(to: message) }
        isTyping = true
    }
    
    private func act(_ action: MessageAction, on message: Message) {
        switch action {
        case .reply: reply(to: message)
        case .copy: UIPasteboard.general.string = message.body
        case .forward: forwarding = message
        case .star, .unstar: Task { await vm.toggleStar(message) }
        case .edit:
            guard blocked == nil else { return }
            compose { vm.startEdit(message) }
            isTyping = true
        case .report: reporting = message
        case .delete: deleting = message
        }
    }
    
    private func delete(_ message: Message) {
        let isLast = message.id == vm.room?.messages.last { !$0.isDeleted }?.id
        Task {
            guard await vm.delete(message) else { return }
            withAnimation(VMotion.resolved(VMotion.listGlide, reduce: reduceMotion)) {
                vm.room?.delete(message.id)
            }
            /// the home row still shows it as the last one
            if isLast { await chats.loadChats() }
        }
    }
    
    private func forward(_ message: Message, to target: ChatTarget) {
        Task {
            guard let chatId = await vm.forward(message, to: target) else { return }
            forwarding = nil
            if chatId != vm.room?.chat.id { router.homePath.append(.chat(chat: target)) }
        }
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
                            vm: vm,
                            onLift: highlight,
                            onReply: reply,
                            onJump: { id in Task { await vm.jump(to: id) } }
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
            .toast(Bindable(blocks).toast)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let blocked {
                    BlockedBar(name: blocked.name.firstName) {
                        Task { await blocks.unblock(blocked) }
                    }
                } else {
                    MessageField(
                        text: $vm.draft,
                        isTyping: $isTyping,
                        composing: vm.composing,
                        quoteName: vm.composing.flatMap { vm.room?.name(of: $0.message.quote) },
                        onCancel: { compose(vm.cancelComposing) },
                        onSend: { Task { await vm.send() } }
                    )
                }
            }
            .overlayPreferenceValue(LiftedRowKey.self) { row in
                if let room = vm.room, let highlighted, let row {
                    GeometryReader { proxy in
                        LiftedMessage(
                            room: room,
                            message: highlighted,
                            messagePadding: proxy.size.width / 4,
                            rowY: proxy[row].minY,
                            isLifted: $isLifted,
                            onReact: { reaction in
                                Task { await vm.react(to: highlighted, with: reaction) }
                            },
                            onAction: { act($0, on: highlighted) },
                            onDrop: { highlightedID = nil }
                        )
                    }
                }
            }
            /// deleted by its sender while it's lifted
            .onChange(of: highlighted == nil) { _, isGone in
                if isGone, highlightedID != nil {
                    highlightedID = nil
                    isLifted = false
                }
            }
            .task { await vm.open() }
            .sheet(item: $forwarding) { message in
                ForwardSheet { forward(message, to: $0) }
                    .toast($vm.toast)
                    .loadingIndicator(vm.isForwarding)
            }
            .alert(
                Text(Strings.messageDeleteTitle),
                isPresented: Binding(presenting: $deleting),
                presenting: deleting
            ) { message in
                Button(role: .cancel) {} label: { Text(Strings.cancel) }
                Button(role: .destructive) {
                    delete(message)
                } label: {
                    Text(Strings.messageDelete)
                }
            } message: { message in
                Text(message.isMine ? Strings.messageDeleteMine : Strings.messageDeleteTheirs)
            }
            .alert(
                Text(Strings.messageReportTitle),
                isPresented: Binding(presenting: $reporting),
                presenting: reporting
            ) { message in
                Button(role: .cancel) {} label: { Text(Strings.cancel) }
                Button(role: .destructive) {
                    Task { await vm.report(message) }
                } label: {
                    Text(Strings.messageReport)
                }
            } message: { _ in
                Text(Strings.messageReportMessage)
            }
            .alert(Text(Strings.messageReported), isPresented: $vm.isReported) {}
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
        /// only passed down, reading it here would measure the whole list again
        let vm: ConversationViewModel
        let onLift: (Message) -> Void
        let onReply: (Message) -> Void
        let onJump: (Message.ID) -> Void
        
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @State private var liftCount = 0
        @State private var isAtBottom = true
        @State private var lastSeenAt: Date?
        @State private var position = ScrollPosition(edge: .bottom)
        
        private var glide: Animation { VMotion.resolved(VMotion.standard, reduce: reduceMotion) }
        
        private var unseenCount: Int {
            guard let lastSeenAt else { return 0 }
            return room.messages.count {
                $0.createdAt > lastSeenAt && !$0.isMine && !$0.isDeleted && $0.event == nil
            }
        }
        
        private func scrollToLatest() {
            withAnimation(glide) { position.scrollTo(edge: .bottom) }
        }
        
        private func startsDay(_ index: Int) -> Bool {
            guard index > 0 else { return true }
            return !Calendar.current.isDate(
                room.messages[index].createdAt,
                inSameDayAs: room.messages[index - 1].createdAt
            )
        }
        
        var body: some View {
            GeometryReader { proxy in
                ScrollViewReader { scroll in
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
                                        room: room,
                                        message: message,
                                        messagePadding: proxy.size.width / 4,
                                        onQuoteTap: { message.replyTo.map(onJump) }
                                    )
                                    .anchorPreference(key: LiftedRowKey.self, value: .bounds) {
                                        message.id == highlightedID ? $0 : nil
                                    }
                                    .opacity(message.id == highlightedID ? 0 : 1)
                                    .padding(.top,isNotSimmialrSender ? VSpace.s : 0)
                                    .padding(.bottom,message == room.messages.last ? VSpace.s : 0)
                                    .background { JumpHighlight(id: message.id, vm: vm) }
                                    /// a small part, a long message may never fit whole
                                    .onScrollVisibilityChange(threshold: 0.1) { isVisible in
                                        guard isVisible, let seenAt = lastSeenAt else { return }
                                        lastSeenAt = max(seenAt, message.createdAt)
                                    }
                                    .onLongPressGesture(minimumDuration: 0.35) {
                                        guard !message.isDeleted else { return }
                                        liftCount += 1
                                        onLift(message)
                                    }
                                    .swipeToReply(isEnabled: !message.isDeleted) { onReply(message) }
                                }
                            }
                        }
                        .padding(.horizontal, VSpace.m)
                    }
                    .defaultScrollAnchor(.bottom)
                    .scrollPosition($position)
                    /// or the rows I'm reading move when the list is measured again
                    .defaultScrollAnchor(isAtBottom ? .bottom : nil, for: .sizeChanges)
                    .scrollDismissesKeyboard(.interactively)
                    /// the part behind the field and the keyboard isn't seen
                    .onScrollGeometryChange(for: Bool.self) {
                        $0.visibleRect.maxY - $0.contentInsets.bottom >= $0.contentSize.height - VSpace.xxl
                    } action: { _, new in
                        isAtBottom = new
                    }
                    .onAppear { lastSeenAt = lastSeenAt ?? room.messages.last?.createdAt }
                    .onChange(of: room.messages.last?.id) {
                        guard isAtBottom || room.messages.last?.isMine == true else { return }
                        scrollToLatest()
                    }
                    .modifier(JumpScroll(scroll: scroll, vm: vm))
                    .overlay(alignment: .bottomTrailing) {
                        ZStack {
                            if !isAtBottom {
                                LatestMessageButton(count: unseenCount, onTap: scrollToLatest)
                                    .transition(.opacity)
                            }
                        }
                        .animation(glide, value: isAtBottom)
                        .padding(VSpace.s)
                    }
                }
            }
            .vHaptic(VHaptic.onLift, trigger: liftCount)
        }
    }
    
    private struct JumpHighlight: View {
        let id: Message.ID
        let vm: ConversationViewModel
        
        var body: some View {
            Color.vAccent.opacity(id == vm.jumpedID ? 0.16 : 0)
                .padding(.horizontal, -VSpace.m)
                .padding(.vertical, -VSpace.xxs)
        }
    }
    
    private struct JumpScroll: ViewModifier {
        let scroll: ScrollViewProxy
        let vm: ConversationViewModel
        
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        /// a new list goes to its bottom first, and would cancel the jump
        @State private var isReady = false
        
        private var glide: Animation { VMotion.resolved(VMotion.standard, reduce: reduceMotion) }
        
        func body(content: Content) -> some View {
            content
                .onAppear { isReady = true }
                .task(id: isReady ? vm.jumpedID : nil) {
                    guard isReady, let jumpedID = vm.jumpedID else { return }
                    withAnimation(glide) { scroll.scrollTo(jumpedID, anchor: .center) }
                    do { try await Task.sleep(for: VMotion.highlightHold) } catch { return }
                    withAnimation(glide) { vm.jumpedID = nil }
                }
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
        let room: ConversationRoom
        let message: Message
        let messagePadding: Double
        var maxLines: Int? = nil
        var onQuoteTap: () -> Void = {}

        var body: some View {
            Group {
                let quote = room.quote(of: message)
                let bubble = Bubble(
                    message: message,
                    quote: quote,
                    quoteName: quote.flatMap(room.name),
                    isStarred: room.starred.contains(message.id),
                    maxLines: maxLines,
                    onQuoteTap: onQuoteTap
                )

                if let sender = room.sender(of: message) {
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
        let room: ConversationRoom
        let message: Message
        let messagePadding: Double
        let rowY: CGFloat
        @Binding var isLifted: Bool
        let onReact: (Reaction?) -> Void
        let onAction: (MessageAction) -> Void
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
                        room: room,
                        message: message,
                        messagePadding: messagePadding,
                        maxLines: isPlaced ? 10 : nil
                    )
                    .scaleEffect(isPlaced ? VMotion.liftScale : 1, anchor: message.isMine ? .trailing : .leading)

                    MessageMenu(
                        actions: MessageAction.all(
                            for: message,
                            isStarred: room.starred.contains(message.id)
                        )
                    ) { action in
                        drop()
                        onAction(action)
                    }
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
        let quote: Quote?
        let quoteName: String?
        let isStarred: Bool
        let maxLines: Int?
        let onQuoteTap: () -> Void
        
        var body: some View {
            VStack(alignment: message.isMine ? .trailing : .leading, spacing: VSpace.xs) {
                if message.isDeleted {
                    DeletedBubble()
                } else {
                    ChatBubble(message.body ?? "", isSent: message.isMine, maxLines: maxLines) {
                        if let quote {
                            MessageQuote(quote: quote, name: quoteName, isSent: message.isMine)
                                .contentShape(.rect)
                                .onTapGesture(perform: onQuoteTap)
                                .accessibilityAddTraits(.isButton)
                        }
                    }
                    .padding(message.isMine ? .leading : .trailing, VSpace.s)
                    .overlay(
                        alignment: message.isMine ? .bottomLeading : .bottomTrailing
                    ) {
                        if !message.reactions.isEmpty {
                            ReactionPill(reactions: message.reactions)
                        }
                    }
                    
                    if isStarred || message.isForwarded || message.isEdited {
                        MessageMarks(message: message, isStarred: isStarred)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: message.isMine ? .trailing : .leading)
        }
    }
    
    private struct DeletedBubble: View {
        var body: some View {
            AppText(Strings.messageDeleted, tone: .secondary)
                .padding(.vertical, VSpace.s)
                .padding(.horizontal, VSpace.m)
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.bubble, style: .continuous)
                        .stroke(.vHairline, lineWidth: VSize.outline)
                }
        }
    }
    
    private struct MessageMarks: View {
        let message: Message
        let isStarred: Bool
        
        var body: some View {
            HStack(spacing: VSpace.xs) {
                if isStarred {
                    Image(systemName: VImagePath.starFill)
                        .font(.caption2)
                        .foregroundStyle(.vTextSecondary)
                        .accessibilityLabel(Text(Strings.messageStarred))
                }
                if message.isForwarded { AppText.caption(Strings.messageForwarded) }
                if message.isEdited { AppText.caption(Strings.messageEdited) }
            }
            .padding(.horizontal, VSpace.s)
            .accessibilityElement(children: .combine)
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
        let composing: Composing?
        let quoteName: String?
        let onCancel: () -> Void
        let onSend: () -> Void
        @Environment(\.layoutDirection) private var layoutDirection
        
        private var hint: LocalizedStringResource {
            if case .reply = composing { return Strings.messageReplyHint }
            return Strings.message
        }

        var body: some View {
            VStack(spacing: 0) {
                if let composing {
                    ComposingBar(composing: composing, name: quoteName, onCancel: onCancel)
                        .transition(.opacity)
                }
                HStack(alignment: .bottom, spacing: 0) {
                    TextField(
                        text: $text,
                        prompt: Text(hint, role: .subhead, tone: .secondary),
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
            }
            .overlay(alignment: .top){
                Rectangle()
                    .fill(.vSurface)
                    .frame(height: 1)
            }
            .background(.vBackground)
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
    .environment(AppRouter())
    .environment(AppContainer().chat)
    .environment(AppContainer().blocks)
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    NavigationStack {
        ChatPage(vm: .preview(.mock))
    }
    .environment(AppRouter())
    .environment(AppContainer().chat)
    .environment(AppContainer().blocks)
    .preferredColorScheme(.light)
}

#Preview("Group") {
    NavigationStack {
        ChatPage(vm: .preview(.mockGroup))
    }
    .environment(AppRouter())
    .environment(AppContainer().chat)
    .environment(AppContainer().blocks)
    .preferredColorScheme(.dark)
}
