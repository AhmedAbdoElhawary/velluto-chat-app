//
//  Strings.swift
//  Velluto
//
//  Created by ahmed elhawary on 24/11/2026.
//

import Foundation

struct Strings {
    static let splashWordmark = LocalizedStringResource("splash.wordmark", defaultValue: "VELLUTO")

    static let skip = LocalizedStringResource("skip", defaultValue: "Skip")

    static let welcome1Title = LocalizedStringResource("welcome1.title", defaultValue: "Conversations,\nkept close.")
    static let welcome1Subtitle = LocalizedStringResource("welcome1.subtitle", defaultValue: "Messages, photos and GIFs with the people who matter, in one quiet place.")
    static let welcome1Bubble1 = LocalizedStringResource("welcome1.bubble1", defaultValue: "Dinner on Friday?")
    static let welcome1Bubble2 = LocalizedStringResource("welcome1.bubble2", defaultValue: "Only if it's Volta.")
    static let receiptRead = LocalizedStringResource("receipt.read", defaultValue: "Read")

    static let welcome2Title = LocalizedStringResource("welcome2.title", defaultValue: "React in\na single tap.")
    static let welcome2Subtitle = LocalizedStringResource("welcome2.subtitle", defaultValue: "Long-press any message to react, reply, forward or star it.")
    static let welcome2Bubble = LocalizedStringResource("welcome2.bubble", defaultValue: "Dinner at Volta on Friday?")

    static let welcome3Title = LocalizedStringResource("welcome3.title", defaultValue: "Private,\nwithout effort.")
    static let welcome3Subtitle = LocalizedStringResource("welcome3.subtitle", defaultValue: "Messages are end-to-end encrypted. Only you and the people you talk to can read them.")

    static let continueText = LocalizedStringResource("continue", defaultValue: "Continue")
    static let getStarted = LocalizedStringResource("getStarted", defaultValue: "Get started")
    static let done = LocalizedStringResource("done", defaultValue: "Done")
    static let save = LocalizedStringResource("save", defaultValue: "Save")

    static let workInProgress = LocalizedStringResource("placeholder.wip", defaultValue: "Work in progress")

    static let tabChats = LocalizedStringResource("tab.chats", defaultValue: "Chats")
    static let tabStories = LocalizedStringResource("tab.stories", defaultValue: "Stories")
    static let tabCalls = LocalizedStringResource("tab.calls", defaultValue: "Calls")
    static let tabSettings = LocalizedStringResource("tab.settings", defaultValue: "Settings")

    static let createAccountTitle = LocalizedStringResource("createAccount.title", defaultValue: "Welcome to Velluto")
    static let createAccountSubtitle = LocalizedStringResource("createAccount.subtitle", defaultValue: "Enter your email and we'll send you a six-digit code.")
    // TODO(ahmed): swap both placeholder links for the real terms and privacy pages, also in the ar column, App Review opens them.
    static let createAccountTerms = LocalizedStringResource("createAccount.terms", defaultValue: "By continuing you agree to the [Terms of Service](https://velluto.app/terms) and [Privacy Policy](https://velluto.app/privacy).")
    static let signIn = LocalizedStringResource("signIn", defaultValue: "Sign in")
    static let fieldEmail = LocalizedStringResource("field.email", defaultValue: "Email")
    static let emailCurrent = LocalizedStringResource("email.current", defaultValue: "Current")
    static let emailNew = LocalizedStringResource("email.new", defaultValue: "New email")
    static let emailFooter = LocalizedStringResource("email.footer", defaultValue: "We'll send a code to both your current and your new email.")

    static let welcomeBackTitle = LocalizedStringResource("welcomeBack.title", defaultValue: "Welcome back")
    static let welcomeBackSubtitle = LocalizedStringResource("welcomeBack.subtitle", defaultValue: "Sign in with your email or @username.")
    static let welcomeBackForgot = LocalizedStringResource("welcomeBack.forgot", defaultValue: "Forgot password?")
    static let welcomeBackWrong = LocalizedStringResource("welcomeBack.wrong", defaultValue: "Wrong email, @username or password.")
    static let fieldEmailOrUsername = LocalizedStringResource("field.emailOrUsername", defaultValue: "Email or @username")

    static let forgotTitle = LocalizedStringResource("forgot.title", defaultValue: "Reset password")
    static let forgotSubtitle = LocalizedStringResource("forgot.subtitle", defaultValue: "Enter your email and we'll send you a code.")
    static let forgotSendCode = LocalizedStringResource("forgot.sendCode", defaultValue: "Send code")
    static let forgotNoPasswordSubtitle = LocalizedStringResource("forgot.noPasswordSubtitle", defaultValue: "Your account has no password yet. Enter your email and we'll send you a code to set one.")

    static let codeTitle = LocalizedStringResource("code.title", defaultValue: "Enter the code")
    static func codeSubtitle(_ email: String) -> LocalizedStringResource {
        LocalizedStringResource("code.subtitle", defaultValue: "Sent to \(email).")
    }
    static let codeEdit = LocalizedStringResource("code.edit", defaultValue: "Edit")
    static let codeResendIn = LocalizedStringResource("code.resendIn", defaultValue: "Resend code in")
    static let codeResend = LocalizedStringResource("code.resend", defaultValue: "Resend code")
    static let codeLabel = LocalizedStringResource("code.label", defaultValue: "Verification code")
    static let codeWrong = LocalizedStringResource("code.wrong", defaultValue: "Wrong code. Try again.")

    static let profileSetupTitle = LocalizedStringResource("profileSetup.title", defaultValue: "Your profile")
    static let profileSetupSubtitle = LocalizedStringResource("profileSetup.subtitle", defaultValue: "Your name, photo and @username are visible to people you chat with.")
    
    // todo: not translated yet
    static let profileName = LocalizedStringResource("profile.name", defaultValue: "Your name")
    static let profileUsername = LocalizedStringResource("profile.username", defaultValue: "username")
    static let profileUsernameFooter = LocalizedStringResource("profile.usernameFooter", defaultValue: "Your @username is how people find you on Velluto.")
    static let profilePhoto = LocalizedStringResource("profile.photo", defaultValue: "Choose profile photo")
    static let profileAbout = LocalizedStringResource("profile.about", defaultValue: "About (optional)")
    static let profileTitle = LocalizedStringResource("profile.title", defaultValue: "Profile")
    static let profileFooter = LocalizedStringResource("profile.footer", defaultValue: "Contacts see your name, photo and about.")
    static let profileUsernameTitle = LocalizedStringResource("username.title", defaultValue: "Username")
    static let usernameFooter = LocalizedStringResource("username.footer", defaultValue: "3 to 20 characters: a–z, 0–9 and _. You sign in with it too.")

    static let passwordCreateTitle = LocalizedStringResource("password.createTitle", defaultValue: "Create a password")
    static let passwordCreateSubtitle = LocalizedStringResource("password.createSubtitle", defaultValue: "You'll sign in with your email or @username and this password.")
    static let passwordNewTitle = LocalizedStringResource("password.newTitle", defaultValue: "New password")
    static func passwordNewSubtitle(_ email: String) -> LocalizedStringResource {
        LocalizedStringResource("password.newSubtitle", defaultValue: "Choose a new password for \(email).")
    }
    static let passwordFooter = LocalizedStringResource("password.footer", defaultValue: "At least 8 characters.")
    static let passwordShow = LocalizedStringResource("password.show", defaultValue: "Show password")
    static let passwordHide = LocalizedStringResource("password.hide", defaultValue: "Hide password")
    static let passwordCurrent = LocalizedStringResource("password.current", defaultValue: "Current password")
    static let passwordWrong = LocalizedStringResource("password.wrong", defaultValue: "Wrong password.")
    static let passwordForgotMessage = LocalizedStringResource("password.forgotMessage", defaultValue: "You'll be signed out, then we'll email you a code to set a new one.")
    static let fieldPassword = LocalizedStringResource("field.password", defaultValue: "Password")
    static let velluto = LocalizedStringResource("appname", defaultValue: "Velluto")
    static let search = LocalizedStringResource("search", defaultValue: "Search")

    static let settingsStarred = LocalizedStringResource("settings.starred", defaultValue: "Starred messages")
    static let settingsNotifications = LocalizedStringResource("settings.notifications", defaultValue: "Notifications")
    static let settingsAppearance = LocalizedStringResource("settings.appearance", defaultValue: "Appearance")
    static let settingsBlocked = LocalizedStringResource("settings.blocked", defaultValue: "Blocked users")
    static let settingsPrivacy = LocalizedStringResource("settings.privacy", defaultValue: "Privacy policy")
    static let settingsTerms = LocalizedStringResource("settings.terms", defaultValue: "Terms of service")
    static let settingsSupport = LocalizedStringResource("settings.support", defaultValue: "Contact support")
    static let settingsInvite = LocalizedStringResource("settings.invite", defaultValue: "Invite a friend")
    static let settingsSignOut = LocalizedStringResource("settings.signOut", defaultValue: "Sign out")
    static let settingsSignOutTitle = LocalizedStringResource("settings.signOutTitle", defaultValue: "Sign out?")
    static let settingsSignOutMessage = LocalizedStringResource("settings.signOutMessage", defaultValue: "You can sign back in any time.")
    static let settingsDelete = LocalizedStringResource("settings.delete", defaultValue: "Delete account")
    static let settingsDeleteTitle = LocalizedStringResource("settings.deleteTitle", defaultValue: "Delete your account?")
    static let themeObsidian = LocalizedStringResource("theme.obsidian", defaultValue: "Obsidian")
    static let cancel = LocalizedStringResource("cancel", defaultValue: "Cancel")
    static let next = LocalizedStringResource("next", defaultValue: "Next")
    static let newChat = LocalizedStringResource("newChat", defaultValue: "New Chat")
    static let newGroup = LocalizedStringResource("newGroup", defaultValue: "New group")

    static let appearanceTheme = LocalizedStringResource("appearance.theme", defaultValue: "Theme")
    static let themePearl = LocalizedStringResource("theme.pearl", defaultValue: "Pearl")
    static let themeAutomatic = LocalizedStringResource("theme.automatic", defaultValue: "Automatic")
    static let appearanceTextSize = LocalizedStringResource("appearance.textSize", defaultValue: "Text size")
    static let appearanceTextSizeReset = LocalizedStringResource("appearance.textSizeReset", defaultValue: "Use iPhone text size")
    static let appearanceSample = LocalizedStringResource("appearance.sample", defaultValue: "This is how messages will look.")
    static let appearanceAppIcon = LocalizedStringResource("appearance.appIcon", defaultValue: "App icon")
    static let appIconGraphite = LocalizedStringResource("appIcon.graphite", defaultValue: "Graphite")
    static let appearanceFooter = LocalizedStringResource("appearance.footer", defaultValue: "Motion follows Reduce Motion in iOS Settings → Accessibility.")

    static let blockedTitle = LocalizedStringResource("blocked.title", defaultValue: "Blocked")
    static func blockedCount(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("blocked.count", defaultValue: "\(count) blocked")
    }
    static let blockedUnblock = LocalizedStringResource("blocked.unblock", defaultValue: "Unblock")
    static let blockedFooter = LocalizedStringResource("blocked.footer", defaultValue: "Blocked people can't message you or find you in search. They aren't told that you blocked them.")

    static let chatsEmptyTitle = LocalizedStringResource("chats.emptyTitle", defaultValue: "No conversations yet")
    static let chatsEmptyBody = LocalizedStringResource("chats.emptyBody", defaultValue: "Search for someone's @username to start your first chat.")
    static let chatsStartChat = LocalizedStringResource("chats.startChat", defaultValue: "Start a chat")
    static let chatsLoading = LocalizedStringResource("chats.loading", defaultValue: "Loading chats")
    static let chatRoomEmptyTitle = LocalizedStringResource("chatRoom.emptyTitle", defaultValue: "No messages yet")
    static let chatRoomEmptyBody = LocalizedStringResource("chatRoom.emptyBody", defaultValue: "Say hi to start the chat.")
    static let message = LocalizedStringResource("message", defaultValue: "Message")
    static let you = LocalizedStringResource("you", defaultValue: "You")
    
    // error handler text
    static let errorOffline = LocalizedStringResource("error.offline", defaultValue: "You're offline. Check your connection and try again.")
    static let errorRateLimited = LocalizedStringResource("error.rateLimited", defaultValue: "Too many tries. Wait a minute and try again.")
    static let errorUnknown = LocalizedStringResource("error.unknown", defaultValue: "Something went wrong. Try again.")
    static let errorInvalidEmail = LocalizedStringResource("error.invalidEmail", defaultValue: "Enter a valid email.")
    static let errorInvalidCode = LocalizedStringResource("error.invalidCode", defaultValue: "Wrong code. Try again.")
    static let errorInvalidCredentials = LocalizedStringResource("error.invalidCredentials", defaultValue: "Wrong email or password.")
    static let errorWeakPassword = LocalizedStringResource("error.weakPassword", defaultValue: "Use at least 8 characters.")
    static let errorSamePassword = LocalizedStringResource("error.samePassword", defaultValue: "Pick a password you haven't used here.")
    static let errorAlreadyExists = LocalizedStringResource("error.alreadyExists", defaultValue: "That's already taken.")
    static let errorNotFound = LocalizedStringResource("error.notFound", defaultValue: "We couldn't find that.")
    static let errorNotConfirmed = LocalizedStringResource("error.notConfirmed", defaultValue: "Confirm your email first.")
    static let errorInvalidInput = LocalizedStringResource("error.invalidInput", defaultValue: "Check what you entered and try again.")
    static let errorTooLarge = LocalizedStringResource("error.tooLarge", defaultValue: "That file is too large.")
    static let errorEmailHasAccount = LocalizedStringResource("error.emailHasAccount", defaultValue: "This email already has an account. Sign in instead.")
    static let usernameExist = LocalizedStringResource("username.exist", defaultValue: "Username already exist.")
    static let usernameInvalid = LocalizedStringResource("username.invalid", defaultValue: "Use 3 to 20 letters, numbers or _.")
    static let usernameAvailable = LocalizedStringResource("username.available", defaultValue: "Available")
    static let yesterday = LocalizedStringResource("date.yesterday", defaultValue: "Yesterday")
    static let messageSend = LocalizedStringResource("message.send", defaultValue: "Send")
    static let messageReply = LocalizedStringResource("message.reply", defaultValue: "Reply")
    static let messageReplyHint = LocalizedStringResource("message.replyHint", defaultValue: "Reply…")
    static let messageCopy = LocalizedStringResource("message.copy", defaultValue: "Copy")
    static let messageForward = LocalizedStringResource("message.forward", defaultValue: "Forward")
    static let messageForwardTo = LocalizedStringResource("message.forwardTo", defaultValue: "Forward to")
    static let messageForwarded = LocalizedStringResource("message.forwarded", defaultValue: "Forwarded")
    static let messageCustomReaction = LocalizedStringResource("message.customReaction", defaultValue: "Custom reaction")
    static let messageStar = LocalizedStringResource("message.star", defaultValue: "Star")
    static let messageUnstar = LocalizedStringResource("message.unstar", defaultValue: "Unstar")
    static let messageStarred = LocalizedStringResource("message.starred", defaultValue: "Starred")
    static let messageEdit = LocalizedStringResource("message.edit", defaultValue: "Edit")
    static let messageEditing = LocalizedStringResource("message.editing", defaultValue: "Editing")
    static let messageEdited = LocalizedStringResource("message.edited", defaultValue: "Edited")
    static let messageReport = LocalizedStringResource("message.report", defaultValue: "Report")
    static let messageReportTitle = LocalizedStringResource("message.reportTitle", defaultValue: "Report this message?")
    static let messageReportMessage = LocalizedStringResource("message.reportMessage", defaultValue: "We get a copy of it to review. The sender isn't told.")
    static let messageReported = LocalizedStringResource("message.reported", defaultValue: "Report sent")
    static let messageDelete = LocalizedStringResource("message.delete", defaultValue: "Delete")
    static let messageDeleteTitle = LocalizedStringResource("message.deleteTitle", defaultValue: "Delete this message?")
    static let messageDeleteMine = LocalizedStringResource("message.deleteMine", defaultValue: "It's deleted for everyone in this chat. This can't be undone.")
    static let messageDeleteTheirs = LocalizedStringResource("message.deleteTheirs", defaultValue: "It's deleted only for you. This can't be undone.")
    static let messageDeleted = LocalizedStringResource("message.deleted", defaultValue: "Message deleted")
    static let messageLatest = LocalizedStringResource("message.latest", defaultValue: "Go to the latest message")
    static let starredEmptyTitle = LocalizedStringResource("starred.emptyTitle", defaultValue: "No starred messages")
    static let starredEmptyBody = LocalizedStringResource("starred.emptyBody", defaultValue: "Long-press a message and tap Star to find it here.")
    static let today = LocalizedStringResource("date.today", defaultValue: "Today")

    static func searchMessages(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("search.messages", defaultValue: "Messages · \(count)")
    }
    static let contactAbout = LocalizedStringResource("contact.about", defaultValue: "About")

    static let group = LocalizedStringResource("group", defaultValue: "Group")
    static let groupAddMembers = LocalizedStringResource("group.addMembers", defaultValue: "Add members")
    static let groupAdd = LocalizedStringResource("group.add", defaultValue: "Add")
    static let groupAdmin = LocalizedStringResource("group.admin", defaultValue: "Admin")
    static let groupCreate = LocalizedStringResource("group.create", defaultValue: "Create")
    static let groupEdit = LocalizedStringResource("group.edit", defaultValue: "Edit group")
    static let groupName = LocalizedStringResource("group.name", defaultValue: "Group name")
    static let groupPhoto = LocalizedStringResource("group.photo", defaultValue: "Choose group photo")
    static func groupCount(_ count: Int, of max: Int) -> LocalizedStringResource {
        LocalizedStringResource("group.count", defaultValue: "\(count) of \(max)")
    }
    static func groupMembers(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("group.members", defaultValue: "\(count) members")
    }
    static func groupSubtitle(_ count: Int) -> LocalizedStringResource {
        LocalizedStringResource("group.subtitle", defaultValue: "Group · \(count) members")
    }
    static func groupRemove(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("group.remove", defaultValue: "Remove \(name)")
    }
    static let groupLeave = LocalizedStringResource("group.leave", defaultValue: "Leave group")
    static let groupLeaveTitle = LocalizedStringResource("group.leaveTitle", defaultValue: "Leave this group?")
    static let groupLeaveMessage = LocalizedStringResource("group.leaveMessage", defaultValue: "You won't get its messages anymore.")
    static let groupLeaveAdminMessage = LocalizedStringResource("group.leaveAdminMessage", defaultValue: "You won't get its messages anymore. The oldest member becomes the admin.")

    static let groupCreatedMe = LocalizedStringResource("group.createdMe", defaultValue: "You created the group")
    static func groupCreated(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("group.created", defaultValue: "\(name) created the group")
    }
    static let groupJoinedMe = LocalizedStringResource("group.joinedMe", defaultValue: "You joined the group")
    static func groupJoined(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("group.joined", defaultValue: "\(name) joined the group")
    }
    static let groupLeftMe = LocalizedStringResource("group.leftMe", defaultValue: "You left the group")
    static func groupLeft(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("group.left", defaultValue: "\(name) left the group")
    }
    //
    static let settingsDeleteMessage = LocalizedStringResource("settings.deleteMessage", defaultValue: "Your profile, photo and messages are deleted for good. This can't be undone.")
    static let settingsDeletePassword = LocalizedStringResource("settings.deletePassword", defaultValue: "Enter your password to confirm it's you.")
    static let accountDeleted = LocalizedStringResource("account.deleted", defaultValue: "Deleted account")
    static let chatClear = LocalizedStringResource("chat.clear", defaultValue: "Clear chat")
    static let chatClearTitle = LocalizedStringResource("chat.clearTitle", defaultValue: "Clear this chat?")
    static let chatClearMessage = LocalizedStringResource("chat.clearMessage", defaultValue: "Its messages are deleted only for you. This can't be undone.")
    
    static func blockedBar(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("blocked.bar", defaultValue: "You blocked \(name)")
    }

    static func contactBlock(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("contact.block", defaultValue: "Block \(name)")
    }
    static func contactBlockTitle(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("contact.blockTitle", defaultValue: "Block \(name)?")
    }
    static let contactBlockMessage = LocalizedStringResource("contact.blockMessage", defaultValue: "They can't message you or find you in search. They aren't told.")
    static func contactReport(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("contact.report", defaultValue: "Report \(name)")
    }
    static func contactReportTitle(_ name: String) -> LocalizedStringResource {
        LocalizedStringResource("contact.reportTitle", defaultValue: "Report \(name)?")
    }
    static let contactReportMessage = LocalizedStringResource("contact.reportMessage", defaultValue: "We get a copy of their last 5 messages to review. They aren't told.")
    static let contactReportAndBlock = LocalizedStringResource("contact.reportAndBlock", defaultValue: "Report and block")
    static let noBlockedUsers = LocalizedStringResource("contact.noBlockedUsers", defaultValue: "There is no blocked users yet.")
}
