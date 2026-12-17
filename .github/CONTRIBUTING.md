# Contributing

Thanks for taking a look. Bug reports, small fixes and translations are all welcome.

I'm building Velluto to learn, so I want to write the big features myself. If you have something larger in mind, [open an issue](https://github.com/AhmedAbdoElhawary/velluto-chat-app/issues/new/choose) and let's talk before you write any code.

## Report a bug

Use the bug report form. The steps to make it happen again matter most. A screenshot or a short recording saves a lot of time.

For a security problem, don't open an issue. Follow [SECURITY.md](SECURITY.md).

## Send a fix

1. Fork the repo and set it up with the [README](../README.md#run-it-yourself). For a visual fix you can skip the backend and put made-up values in `Secrets.xcconfig`. That's enough to build and use the previews.
2. Create a branch from `main`, like `fix/reply-crash`.
3. Make your change. One pull request, one thing.
4. Build it and try it in the simulator. There are no automated tests yet, so this is the check.
5. Open the pull request and say what changed and why.

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org), with the feature in brackets:

```
fix(chat): keep the reply when the app goes to the background
```

## A few rules for the code

- **Layers:** views call view models, view models call repository protocols, and only `Data` touches Supabase.
- **Design:** colors, sizes, fonts and animations come from `VellutoKit`. The app is black, white and gray only.
- **Text:** every string goes in `Strings`, with English and Arabic both filled in `Localizable.xcstrings`.
- **Previews:** every screen has an Obsidian (dark) and a Pearl (light) preview.
- **Database:** add a new migration, don't edit an old one. Every table needs row-level security.
- **Dependencies:** `supabase-swift` is the only one. Please don't add another without asking.

## Translations

English and Arabic live in `Velluto/Velluto/Localizable.xcstrings`. If a line reads badly, fix it and send a pull request. For a new language, open an issue first.

By taking part you agree to the [code of conduct](CODE_OF_CONDUCT.md).
