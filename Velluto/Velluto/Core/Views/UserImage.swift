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
    /// TODO: handle this for image
    var imageSource: String = "SC"

    var body: some View {
        if size == .large {
            AppText(verbatim: imageSource, role: .largeTitle)
                .frame(width: VSize.avatar * 2, height: VSize.avatar * 2)
                .background(.vRaised, in: .circle)

        } else if size == .medium {
            AppText(verbatim: imageSource, role: .storyCaption)
                .frame(width: VSize.avatar, height: VSize.avatar).background(
                    .vRaised,
                    in: .circle
                )

        } else if size == .small {
            Text(verbatim: imageSource).font(.system(size: 15,weight: .medium, design: .serif))
                .frame(width: VSize.avatar / 1.5, height: VSize.avatar / 1.5)
                .background(.vRaised, in: .circle)

        }else if size == .verySmall {
            AppText(verbatim: imageSource, role: .subName)
                .frame(width: VSize.avatar / 2, height: VSize.avatar / 2)
                .background(.vRaised, in: .circle)

        }
    }
}

#Preview("Obsidian") {
    UserImage(size: .small, imageSource: "SC")
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    UserImage(imageSource: "SC")
        .preferredColorScheme(.light)
}
