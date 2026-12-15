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
    @State private var highlighted: Message?
    @State private var reactions: [Message.ID: Reactions] = [:]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isTyping: Bool
    
    private func highlight(_ message: Message?) {
        withAnimation(VMotion.resolved(VMotion.lift, reduce: reduceMotion)) {
            highlighted = message
            isTyping = false
        }
    }
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                if let room = vm.room {
                    if room.messages.isEmpty {
                        ChatRoomEmptyView()
                    } else {
                        Messages(room: room, reactions: $reactions, onLift: highlight)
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
                MessageField(text: $vm.draft, isTyping: $isTyping) { Task { await vm.send() }
                }
                
                if let highlighted {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .overlay { Color.vBackground.opacity(0.7) }
                        .ignoresSafeArea()
                        .onTapGesture { highlight(nil) }
                    
                    GeometryReader { proxy in
                        SingleMessage(
                            message: highlighted,
                            sender: vm.room?.sender(of: highlighted),
                            messagePadding: proxy.size.width / 4,
                            reaction: $reactions[highlighted.id],
                            isHighlighted: true,
                            maxLines: 10
                        )
                        .padding(.horizontal, VSpace.m)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
            .task { await vm.open() }
            .vHaptic(VHaptic.onReactionPick, trigger: reactions)
            .toolbar {
                if highlighted == nil {
                    ToolbarItem(placement: .principal) { ChatInfoBar(title: vm.title) }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(highlighted != nil)
            .background(.vBackground)
        }
    }
    
    private struct ChatInfoBar: View {
        let title: String
        
        var body: some View {
            HStack {
                UserImage(size: .small, imageSource: title.nameShortCut)
                AppText(verbatim: title, role: .headerName)
            }
            .padding(.vertical, VSpace.s)
            .padding(.leading, VSpace.m)
        }
    }
    
    private struct Messages: View {
        let room: ConversationRoom
        @Binding var reactions: [Message.ID: Reactions]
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
                            
                            SingleMessage(
                                message: message,
                                sender: room.sender(of: message),
                                messagePadding: proxy.size.width / 4,
                                reaction: $reactions[message.id]
                            )
                            .padding(.top,isNotSimmialrSender ? VSpace.s : 0)
                            .padding(.bottom,message == room.messages.last ? VSpace.s : 0)
                            .onLongPressGesture(minimumDuration: 0.35) {
                                liftCount += 1
                                onLift(message)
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
    
    private struct SingleMessage: View {
        let message: Message
        let sender: Contact?
        let messagePadding: Double
        @Binding var reaction: Reactions?
        var isHighlighted = false
        var maxLines: Int? = nil
        
        var body: some View {
            VStack {
                if isHighlighted {
                    ReactionBar(reactions: reaction) { reaction = $0 }
                }
                
                let bubble = Bubble(message: message, reaction: reaction, maxLines: maxLines)
                
                if let sender {
                    GroupBubble(sender: sender) { bubble }
                } else {
                    bubble
                }
                
                if isHighlighted { DropMenuOfHighlightedMessage() }
            }
            .padding(message.isMine ? .leading : .trailing, messagePadding)
        }
    }
    
    private struct GroupBubble<Content: View>: View {
        let sender: Contact
        @ViewBuilder let bubble: Content
        
        var body: some View {
            HStack(alignment: .bottom) {
                UserImage(size: .verySmall, imageSource: sender.imageSource)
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
        let reaction: Reactions?
        let maxLines: Int?
        
        var body: some View {
            ChatBubble(message.body ?? "", isSent: message.isMine, maxLines: maxLines)
                .padding(message.isMine ? .leading : .trailing, VSpace.s)
                .overlay(
                    alignment: message.isMine ? .bottomLeading : .bottomTrailing
                ) {
                    if let reaction {
                        Image(systemName: reaction.imagePath)
                            .font(.system(size: VSize.xm))
                            .padding(.vertical, VSpace.xs)
                            .padding(.horizontal, VSpace.xm)
                            .background(.vRaised, in: .capsule)
                            .padding(VSpace.xxs)
                            .background(.vBackground, in: .capsule)
                    }
                }
                .frame(maxWidth: .infinity, alignment: message.isMine ? .trailing : .leading)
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
