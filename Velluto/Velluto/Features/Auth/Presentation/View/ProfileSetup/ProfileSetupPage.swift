//
//  ProfileSetup.swift
//  Velluto
//
//  Created by ahmed elhawary on 26/11/2026.
//

import PhotosUI
import SwiftUI
import VellutoKit

struct ProfileSetupPage: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(AppRouter.self) private var router
    @Environment(\.displayScale) private var displayScale
    @State private var name: String = ""
    @State private var username: String = ""
    @State private var about: String = ""
    @State private var isPicking = false
    @State private var photo: PhotosPickerItem?
    @State private var image: Image?
    @State private var imageData: Data?

    private var isUserProfileLoading: Bool {
        if case .loading = auth.createProfileState { true } else {false}
    }
    private var isUsernameAvialable: Bool {
        if case .success(let value) = auth.usernameState {
            value
        } else {
            false
        }
    }

    private var subMessage: (LocalizedStringResource, TextTone?) {

        return switch field {
        case .name: ("", nil)
        case .username:
            switch auth.usernameState {
            case .failed(let value):
                (value.message ?? Strings.errorUnknown, .error)
            case .success(false):
                (Strings.usernameExist, .error)

            default:
                ("", nil)

            }

        case .about: ("", nil)
        default: ("", nil)

        }
    }

    @FocusState private var field: Field?

    private var isComplete: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && isUsernameAvialable
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpace.xm) {
            AppText.display(Strings.profileSetupTitle)

            AppText.subhead(Strings.profileSetupSubtitle, lineLimit: nil)

            Button {
                isPicking = true
            } label: {
                Circle()
                    .fill(.vSurface).strokeBorder(
                        .vHairline,
                        lineWidth: VSize.outline
                    )
                    .frame(
                        width: VSize.profileAvatar,
                        height: VSize.profileAvatar
                    )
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
                                    .font(
                                        .system(size: VSize.mx, weight: .medium)
                                    )
                                    .foregroundStyle(.vOnAccent)
                            }
                    }
            }
            .buttonStyle(.plain)
            .photosPicker(
                isPresented: $isPicking,
                selection: $photo,
                matching: .images
            )
            .accessibilityLabel(Text(Strings.profilePhoto))
            .frame(maxWidth: .infinity)
            .padding(.vertical, VSpace.m)

            FieldCard {
                TextField(
                    text: $name,
                    prompt: Text(Strings.profileName, role: .subhead)
                ) {
                }
                .textContentType(.name)
                .tint(.vAccent)
                .focused($field, equals: .name)
                .submitLabel(.next)
                .onSubmit { field = .username }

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
                    .focused($field, equals: .username)
                    .submitLabel(.next)
                    .onSubmit { field = .about }
                    //                    .onChange(of: username) { _, typed in
                    //
                    //                    }
                    .task(id: username) {
                        await auth.checkUsername(username)

                    }

                    switch auth.usernameState {
                    case .loading: ProgressView()
                    case .success(true):
                        Image(systemName: VImagePath.checkCircle)
                            .foregroundStyle(.vAccent)

                    default: EmptyView()
                    }

                }

                TextField(
                    text: $about,
                    prompt: Text(Strings.profileAbout, role: .subhead)
                ) {
                }
                .tint(.vAccent)
                .focused($field, equals: .about)
                .submitLabel(.continue)
                .onSubmit(next)
            }

            AppText.caption(subMessage.0, tone: subMessage.1, lineLimit: nil)
                .padding(.horizontal, VSpace.m)

            Spacer()

            PrimaryButton(
                label: Strings.continueText,
                enable: isComplete,
                onTap: next
            )

        }.frame(
            maxWidth: .infinity,
            maxHeight: .infinity,
            alignment: .topLeading
        )
        .padding(.all, VSpace.x24)
        .background(.vBackground)
        /// the email is verified by now, going back would only resend a code
        .navigationBarBackButtonHidden()
        .onAppear { field = .name }
        .task(id: photo) { await fetchImage() }
        .loadingIndicator(isUserProfileLoading)

    }

    private func fetchImage() async {
        guard let data = try? await photo?.loadTransferable(type: Data.self),
            let picked = UIImage(data: data)
        else { return }
        /// a camera photo is ~48MP, decoding it whole for a 120pt circle wastes memory
        let scale =
            VSize.profileAvatar * displayScale
            / min(picked.size.width, picked.size.height)
        let size = CGSize(
            width: picked.size.width * scale,
            height: picked.size.height * scale
        )
        if let thumbnail = await picked.byPreparingThumbnail(ofSize: size) {
            image = Image(uiImage: thumbnail)
            imageData = thumbnail.jpegData(compressionQuality: 0.8)
        }
    }
    private func next() {
        Task {
            await auth.createProfile(
                UserProfileSetup(
                    image: imageData,
                    name: name,
                    username: username,
                    about: about
                )
            )

            guard case .success(let status) = auth.createProfileState else { return }
            router.open(status)
        }
    }
}

private enum Field { case name, username, about }

#Preview("Obsidian") {
    let app = AppContainer().auth
    ProfileSetupPage()
        .environment(app)
        .environment(AppRouter())
        .preferredColorScheme(.dark)
}

#Preview("Pearl") {
    let app = AppContainer().auth
    ProfileSetupPage()
        .environment(app)
        .environment(AppRouter())
        .preferredColorScheme(.light)
}
