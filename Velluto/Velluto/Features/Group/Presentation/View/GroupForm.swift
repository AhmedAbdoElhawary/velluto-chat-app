//
//  GroupForm.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import SwiftUI
import VellutoKit

struct GroupForm: View {
    @Binding var name: String
    @Binding var photo: Data?
    var imageURL: URL?

    var body: some View {
        VStack(spacing: VSpace.x24) {
            AvatarPicker(
                data: $photo,
                label: Strings.groupPhoto,
                icon: VImagePath.userGroup,
                imageURL: imageURL
            )

            TextField(
                text: $name,
                prompt: Text(Strings.groupName, role: .subhead)
            ) {
                Text(Strings.groupName)
            }
            .tint(.vAccent)
            .submitLabel(.done)
            .padding(.all, VSpace.m)
            .background(.vRaised, in: .rect(cornerRadius: VRadius.group, style: .continuous))
        }
        .padding(.all, VSpace.m)
    }
}
