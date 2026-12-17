<div align="center">

<img src="Velluto/Velluto/Core/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-Obsidian-1024.png" width="112" alt="Velluto app icon">

# Velluto

A black and white iPhone messenger, built with SwiftUI and Supabase.

![iOS 18+](https://img.shields.io/badge/iOS-18%2B-black)
![Swift 6](https://img.shields.io/badge/Swift-6-black)
[![MIT license](https://img.shields.io/badge/license-MIT-black)](LICENSE)

</div>

I come from Flutter, and Velluto is how I'm learning SwiftUI: by building a real app and taking it all the way to the App Store. It's still in progress, i am still trying to publish this app to app store.

## Demo

<!-- TODO(ahmed): replace the line below with the screen recording. Edit this file on github.com and drag the .mp4 in, GitHub turns it into a player -->

_Screen recording coming soon._

<!-- TODO(ahmed): save the screenshots in docs/media/ with these names, then take this table out of the comment
| Chats | Conversation | Group info | Light theme |
|---|---|---|---|
| <img src="docs/media/chats.png" width="200" alt="Chats list"> | <img src="docs/media/conversation.png" width="200" alt="A conversation"> | <img src="docs/media/group.png" width="200" alt="Group info"> | <img src="docs/media/pearl.png" width="200" alt="Chats in the light theme"> |
-->

## What it does

- **Chats:** one-to-one and group chats that update live
- **Messages:** reply, react, edit, forward, star and delete
- **Search:** find people by @username, and find old messages by text
- **Account:** sign up with a code sent to your email, then sign in with your email or @username
- **Safety:** block people, and report a person or a message
- **Look:** a dark theme (Obsidian) and a light one (Pearl), in English and Arabic

Photos, voice notes and stories are designed but not built yet.

## Run it yourself

You need a Mac with Xcode 27, a free [Supabase](https://supabase.com) project and the [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started).

**1. Get the code**

```bash
git clone https://github.com/AhmedAbdoElhawary/velluto-chat-app.git
cd velluto-chat-app
```

**2. Set up the backend**

This creates the tables and deploys the function that handles @username sign-in. Your project ref is in the Supabase dashboard URL.

```bash
supabase init
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
supabase functions deploy sign-in --no-verify-jwt
```

Then, in the Supabase dashboard under Authentication:

- Set the email code length to 6 and its expiry to 600 seconds.
- Set the minimum password length to 8.
- Paste the emails from [`supabase/templates`](supabase/templates) into the matching templates. The app asks for a code, and the default emails send a link.

Supabase's built-in email only reaches members of your Supabase team. Sign up with one of those addresses, or add your own SMTP sender.

**3. Add your keys**

Create `Velluto/Secrets.xcconfig`. Git ignores it, and the app doesn't build without it.

```
SUPABASE_HOST = YOUR_PROJECT_REF.supabase.co
SUPABASE_KEY = YOUR_PUBLISHABLE_KEY
```

Leave `https://` out of the host, the app adds it.

**4. Run**

Open `Velluto/Velluto.xcodeproj`, pick an iPhone simulator and press ⌘R.

## How the code is organized

```
Velluto/
├── Velluto/
│   ├── Core/              shared code: navigation, errors, strings
│   └── Features/          one folder per feature: Auth, Home, Conversation, Group...
│       └── <Feature>/
│           ├── Presentation/   SwiftUI views and view models
│           ├── Domain/         models, rules and repository protocols
│           └── Data/           Supabase calls
└── Packages/VellutoKit/   design system: colors, text styles, components
supabase/                  database migrations, sign-in function, email templates
docs/                      design notes and decisions
```

A view talks to its view model, the view model talks to a repository protocol, and `Data` implements that protocol with Supabase. Views never call Supabase directly.

## Read more

- [CONTEXT.md](CONTEXT.md): what words like Chat, Member and Star mean in this project
- [docs/adr](docs/adr): the big decisions and why I made them
- [docs/design](docs/design): colors, components, motion and screens

## Contributing

Bug reports, small fixes and translations are welcome. For anything bigger, open an issue first. The details are in [CONTRIBUTING.md](.github/CONTRIBUTING.md).

Found a security problem? Please [report it privately](.github/SECURITY.md).

## License

[MIT](LICENSE)
