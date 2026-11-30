//
//  Welcome1.swift
//  Velluto
//
//  Created by ahmed elhawary on 24/11/2026.
//

import Playgrounds
import SwiftUI
import VellutoKit

struct WelcomeSkiltone<Content: View>: View {
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource
    let content: Content

    var body: some View {
        VStack {
            content
                .padding(.horizontal, VSpace.x24)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity,
                    alignment: .center
                )
                .background { VAmbientGlow() }

            //
            VStack {
                AppText.display(title, lineLimit: nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.trailing, VSpace.x24)
                    .padding(.bottom, VSpace.m)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )

                //
                AppText.subhead(subtitle, lineLimit: nil)
                    .fixedSize(horizontal: false, vertical: true)

                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding(.bottom, VSpace.m)

            }

        }.padding(.horizontal, VSpace.x24)

    }
}
