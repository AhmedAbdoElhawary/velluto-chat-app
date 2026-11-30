//
//  ProfileSetup.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import PhotosUI
import SwiftUI
import VellutoDomain
import VellutoKit

struct ProfileSetupPage: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.displayScale) private var displayScale
    @State private var name: String = ""
    @State private var username: String = ""
    @State private var about: String = ""
    @State private var isPicking = false
    @State private var photo: PhotosPickerItem?
    @State private var image: Image?
    @State private var isDone = false
    private var isComplete: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && Username.isValid(username)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xm) {
            AppText.display(Strings.profileSetupTitle)

            AppText.subhead(Strings.profileSetupSubtitle, lineLimit: nil)

            Button {
                isPicking = true
            } label: {
                Circle()
                    .fill(.vSurface).strokeBorder(.vHairline, lineWidth: VSize.outline)
                    .frame(width: VSize.profileAvatar, height: VSize.profileAvatar)
                    .overlay {
                        if let image {
                            image
                                .resizable()
                                .scaledToFill()
                                .clipShape(.circle)
                        } else {
                            Image(systemName: VImagePath.person)
                                .font(.system(size: VSize.xxl, weight: .light))
                                .foregroundStyle(.vTextSecondary)
                        }
                    }
                    .overlay(alignment: .bottomTrailing) {
                        Circle()
                            .fill(.vAccent)
                            .frame(width: VSize.xl2, height: VSize.xl2)
                            .overlay {
                                Image(systemName: VImagePath.camera)
                                    .font(.system(size: VSize.mx, weight: .medium))
                                    .foregroundStyle(.vOnAccent)
                            }
                    }
            }
            .buttonStyle(.plain)
            .photosPicker(isPresented: $isPicking, selection: $photo, matching: .images)
            .accessibilityLabel(Text(Strings.profilePhoto))
            .frame(maxWidth: .infinity)
            .padding(.vertical, VSpace.m)

            VStack(alignment: .leading, spacing: 0) {
                TextField(
                    text: $name,
                    prompt: Text(Strings.profileName, role: .subhead)
                ) {
                }
                .padding(.all, VSpace.m)
                .textContentType(.name)
                .tint(.vAccent)

                Divider()

                HStack(spacing: 0) {
                    AppText(verbatim: "@")
                    TextField(
                        text: $username,
                        prompt: Text(Strings.profileUsername, role: .subhead)
                    ) {
                    }
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .tint(.vAccent)
                    .onChange(of: username) { _, typed in
                        username = Username.normalized(typed)
                    }
                }
                .padding(.all, VSpace.m)

                Divider()

                TextField(
                    text: $about,
                    prompt: Text(Strings.profileAbout, role: .subhead)
                ) {
                }
                .padding(.all, VSpace.m)
                .tint(.vAccent)

            }
            .background(.vSurface, in: .rect(cornerRadius: VRadius.button))

            AppText.caption(Strings.profileUsernameFooter, lineLimit: nil)
                .padding(.horizontal, VSpace.m)

            Spacer()

            PrimaryButton(label: Strings.done, enable: isComplete) {
                isDone = true
                withAnimation(
                    reduceMotion
                        ? .easeInOut(duration: VMotion.launchReducedFade)
                        : VMotion.launch
                ) {
                    router.phase = .main
                }
            }

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
        .vHaptic(VHaptic.onProfileDone, trigger: isDone)
        .task(id: photo) {
            guard let data = try? await photo?.loadTransferable(type: Data.self),
                let picked = UIImage(data: data)
            else { return }
            /// a camera photo is ~48MP, decoding it whole for a 120pt circle wastes memory
            let scale = VSize.profileAvatar * displayScale / min(picked.size.width, picked.size.height)
            let size = CGSize(width: picked.size.width * scale, height: picked.size.height * scale)
            if let thumbnail = await picked.byPreparingThumbnail(ofSize: size) {
                image = Image(uiImage: thumbnail)
            }
        }

    }
}

#Preview("Obsidian") {
    ProfileSetupPage()
        .environment(AppRouter())
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    ProfileSetupPage()
        .environment(AppRouter())
        .preferredColorScheme(.light)
}
