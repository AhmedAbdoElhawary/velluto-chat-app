//
//  AvatarPicker.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import PhotosUI
import SwiftUI
import VellutoKit

struct AvatarPicker: View {
    @Binding var data: Data?
    let label: LocalizedStringResource
    var icon = VImagePath.person
    /// the photo it has now, when editing
    var imageURL: URL?

    @Environment(\.displayScale) private var displayScale
    @State private var isPicking = false
    @State private var photo: PhotosPickerItem?

    var body: some View {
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
                    if let data, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .clipShape(.circle)
                    } else if let imageURL {
                        AsyncImage(url: imageURL) {
                            $0.resizable().scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                        .clipShape(.circle)
                    } else {
                        Image(systemName: icon)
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
        .accessibilityLabel(Text(label))
        .task(id: photo) { await fetchImage() }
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
            self.data = thumbnail.jpegData(compressionQuality: 0.8)
        }
    }
}
