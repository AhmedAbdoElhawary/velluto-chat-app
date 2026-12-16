//
//  AvatarURL.swift
//  Velluto
//
//  Created by ahmed elhawary on 15/12/2026.
//

import Foundation
import Supabase

extension String {
    var avatarURL: URL? {
        try? AppContainer.client.storage.from("avatars").getPublicURL(path: self)
    }
}
