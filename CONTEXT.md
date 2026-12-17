# Velluto

A private iPhone messenger: 1:1 and group chats, voice notes, media, 24-hour stories and calls. These are the words code, docs and reviews use for its concepts.

## Language

### People

**Account**:
The person signed in on this device, identified by their verified email. They sign in with that email or their @username, plus a password.
_Avoid_: User, Me

**Unfinished account**:
An Account that verified its email but has no Profile or no password yet. Opening the app or signing in picks sign-up up where it stopped instead of opening Chats.
_Avoid_: Partial user, pending account

**Verification code**:
The six-digit code emailed to prove the Account owns its email, at sign-up, when resetting the password and when changing the email.
_Avoid_: OTP, PIN, token

**Profile**:
What contacts see of the Account: name, @username, photo and about line.
_Avoid_: Bio, user info

**Username**:
The unique @name people use to find an Account: lowercase a–z, 0–9 and _, 3 to 20 characters.
_Avoid_: Handle, nickname

**Contact**:
Another person the Account can chat with, found by their @username. Velluto has no phone numbers.
_Avoid_: Friend, user, peer

**Presence**:
Whether a Contact is online right now, or when they were last seen.
_Avoid_: Status, activity

### Chats

**Chat**:
A thread of messages between the Account and one or more Contacts, either direct (1:1) or a Group.
_Avoid_: Conversation (only the name of the screen that shows a Chat), thread, room

**Group**:
A Chat of kind group: it has a title and a photo, and holds up to 32 Contacts plus the Account. A Group with only two people in it is still a Group.
_Avoid_: Group chat as a separate thing, channel

**Member**:
A person in a Group, the Account included. Any Member can leave.
_Avoid_: Participant, user

**Admin**:
The Member who can edit a Group and add people to it. At first the one who created it; when the Admin leaves, the oldest Member takes over.
_Avoid_: Owner, creator

**Message**:
One thing sent in a Chat, like a line of text or an image. Only the people in the Chat can read it.
_Avoid_: Post, text (it can be an image)

**System message**:
A line the Chat writes by itself when a Group is created or a Member joins or leaves. It can't be edited or reacted to.
_Avoid_: Event, notification

**Reaction**:
The one symbol a person puts on a Message: one of the main six, like a heart, or a custom icon. Each person has at most one per Message, and picking it again removes it.
_Avoid_: Emoji, like

**Reply**:
A Message that quotes an earlier Message from the same Chat. When the quoted one is gone, the quote reads "Message deleted".
_Avoid_: Thread, answer

**Forwarded message**:
A new Message with the text of another one, sent to a different Chat and marked "Forwarded". It doesn't say who wrote the first one.
_Avoid_: Share, repost

**Star**:
A private mark the Account puts on a Message to find it again in Starred messages. Nobody else sees it.
_Avoid_: Save, store, favorite, bookmark

**Deleted message**:
My own Message is deleted for everyone and its text is wiped. A Message from someone else is deleted only for me. Its row stays in the chat and reads "Message deleted".
_Avoid_: Unsend, remove, archive

**Report**:
A copy of someone else's Message sent to me, the developer, to review. The sender isn't told.
_Avoid_: Flag, complaint

**Receipt**:
The Sending, Delivered or Read mark on an outgoing Message.
_Avoid_: Tick, check, status

**Story**:
A photo or a line of text shared with contacts that disappears after 24 hours.
_Avoid_: Moment (marketing copy only), status, post
