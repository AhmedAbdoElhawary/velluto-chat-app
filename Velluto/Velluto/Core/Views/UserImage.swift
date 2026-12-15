//
//  UserImage.swift
//  Velluto
//
//  Created by ahmed elhawary on 29/11/2026.
//
import SwiftUI
import VellutoKit

enum UserImageSize {
    case large, medium, small, verySmall

    var side: CGFloat {
        switch self {
        case .large: VSize.avatar * 2
        case .medium: VSize.avatar
        case .small: VSize.avatar / 1.5
        case .verySmall: VSize.avatar / 2
        }
    }

    var role: TextRole {
        switch self {
        case .large: .largeTitle
        case .medium: .storyCaption
        case .small: .headerName
        case .verySmall: .subName
        }
    }
}

struct UserImage: View {
    var size: UserImageSize = .medium
    let title: String
    var imageURL: URL?

    var body: some View {
        AsyncImage(url: imageURL) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
                AppText(verbatim: title.nameShortCut, role: size.role)
            }
        }
        .frame(width: size.side, height: size.side)
        .background(.vRaised)
        .clipShape(.circle)
    }
}

#Preview("Obsidian") {
    UserImage(
        size: .large,
        title: "Elena Marchetti",
        imageURL: URL(string: "https://img.magnific.com/free-photo/closeup-scarlet-macaw-from-side-view-scarlet-macaw-closeup-head_488145-3540.jpg?semt=ais_hybrid&w=740&q=80")
    )
    .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    UserImage(title: "Elena Marchetti")
        .preferredColorScheme(.light)
}
