//
//  UserImage.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//
import SwiftUI
import VellutoKit

enum UserImageSize { case large, medium, small, verySmall }
struct UserImage: View {
    var size: UserImageSize = .medium
    var initials: String = "SC"

    var body: some View {
        if size == .large {
            AppText(verbatim: initials, role: .largeTitle)
                .frame(width: VSize.avatar * 2, height: VSize.avatar * 2)
                .background(.vRaised, in: .circle)

        } else if size == .medium {
            AppText(verbatim: initials, role: .storyCaption)
                .frame(width: VSize.avatar, height: VSize.avatar).background(
                    .vRaised,
                    in: .circle
                )

        } else if size == .small {
            Text(verbatim: initials).font(.system(size: 15,weight: .medium, design: .serif))
                .frame(width: VSize.avatar / 1.5, height: VSize.avatar / 1.5)
                .background(.vRaised, in: .circle)

        }else if size == .verySmall {
            AppText(verbatim: initials, role: .subName)
                .frame(width: VSize.avatar / 2, height: VSize.avatar / 2)
                .background(.vRaised, in: .circle)

        }
    }
}

#Preview("Obsidian") {
    UserImage(size: .small)
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    UserImage()
        .preferredColorScheme(.light)
}
