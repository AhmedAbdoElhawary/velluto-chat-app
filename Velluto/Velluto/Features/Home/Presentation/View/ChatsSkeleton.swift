////
////  ChatsSkeleton.swift
////  Velluto
////
////  Created by ahmed elhawary on 30/11/2026.
////
//
//import SwiftUI
//import VellutoKit
//
//struct ChatsSkeleton: View {
//    @Environment(\.accessibilityReduceMotion) private var reduceMotion
//
//    var body: some View {
//        VStack(spacing: 0) {
//            ForEach(0..<8, id: \.self) { _ in
//                ChatRow()
//            }
//        }
//        .redacted(reason: .placeholder)
//        .phaseAnimator(reduceMotion ? [1] : [1, VMotion.skeletonDim]) { content, opacity in
//            content.opacity(opacity)
//        } animation: { _ in
//            VMotion.skeletonPulse
//        }
//        .accessibilityElement(children: .ignore)
//        .accessibilityLabel(Text(Strings.chatsLoading))
//    }
//}
//
//#Preview("Obsidian") {
//    ChatsSkeleton()
//        .frame(maxHeight: .infinity, alignment: .top)
//        .background(.vBackground)
//        .preferredColorScheme(.dark)
//}
//
//#Preview("Pearl") {
//    ChatsSkeleton()
//        .frame(maxHeight: .infinity, alignment: .top)
//        .background(.vBackground)
//        .preferredColorScheme(.light)
//}
