//
//  AppContainer.swift
//  Velluto
//
//  Created by ahmed elhawary on 11/12/2026.
//

import Foundation
import Supabase

final class AppContainer {
    static let client = SupabaseClient(
        supabaseURL: URL(
            string:
                "https://\(Bundle.main.object(forInfoDictionaryKey: "SupabaseHost") as! String)"
        )!,
        supabaseKey: Bundle.main.object(forInfoDictionaryKey: "SupabaseKey")
            as! String,
        /// the launch reads the stored session itself, it doesn't wait for a refresh
        options: SupabaseClientOptions(
            auth: .init(emitLocalSessionAsInitialSession: true)
        )
    )

    
    let auth: AuthViewModel
    let chat: ChatViewModel
    let blocks = BlockViewModel(
        blocks: BlockRepositoryImpl(data: BlockDataSource(client: AppContainer.client))
    )
    
    func conversation(_ target: ChatTarget, startID: Message.ID? = nil) -> ConversationViewModel {
        let repo = ConversationRepositoryImpl(data: ConversationDataSource(client: Self.client))
        return ConversationViewModel(
            target: target,
            startID: startID,
            conversation: repo,
            sendMessageUseCase: SendMessageUseCase(conversation: repo),
            editMessageUseCase: EditMessageUseCase(conversation: repo)
        )
    }
    
    func starred() -> StarredViewModel {
        StarredViewModel(
            conversation: ConversationRepositoryImpl(data: ConversationDataSource(client: Self.client))
        )
    }

    func groupInfo(_ chat: Chat) -> GroupInfoViewModel {
        let repo = GroupRepositoryImpl(data: GroupDataSource(client: Self.client))
        return GroupInfoViewModel(
            chat: chat,
            group: repo,
            editGroupUseCase: EditGroupUseCase(group: repo)
        )
    }

    func profile() -> ProfileViewModel {
        let repo = ProfileRepositoryImpl(data: ProfileDataSource(client: Self.client))
        return ProfileViewModel(
            profile: repo,
            editProfileUseCase: EditProfileUseCase(profile: repo),
            emailValidation: EmailValidationUseCase(
                auth: AuthRepositoryImpl(data: AuthDataSource(client: Self.client))
            ),
            changePasswordUseCase: ChangePasswordUseCase(profile: repo)
        )
    }

    init() {
        let repo = AuthRepositoryImpl(data: AuthDataSource(client: Self.client))
        auth = AuthViewModel(
            auth: repo,
            emailValidation: EmailValidationUseCase(auth: repo),
            emailCodeValidation: EmailCodeValidationUseCase(auth: repo),
            usernameUseCase: UsernameAvailableUseCase(auth: repo),
            createProfileUseCase: CreateProfileUseCase(auth: repo),
            createPasswordUseCase: CreatePasswordUseCase(auth: repo),
            signInUseCase: SignInUseCase(auth: repo),
        )
        // --------
        let chatRepo = ChatRepositoryImpl(data: ChatDataSource(client: Self.client))
        
        chat = ChatViewModel(
            chat: chatRepo,
            searchUseCase: SearchForUserUseCase(chat: chatRepo),
            chatsUseCase: ChatsUseCase(chat: chatRepo),
            createGroupUseCase: CreateGroupUseCase(
                group: GroupRepositoryImpl(data: GroupDataSource(client: Self.client))
            )
        )
    }

}
