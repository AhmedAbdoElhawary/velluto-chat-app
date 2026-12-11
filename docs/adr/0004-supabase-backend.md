# Supabase is the whole backend

The app goes live on Supabase now instead of mock data, and the Node.js backend planned for after v1 is dropped. Supabase runs auth, the database, realtime chat and storage. The app talks to it through `supabase-swift`, the one third-party dependency, pinned to the stable 2.x line.

## Considered options

- Mocks for v1, then a Node.js backend. Rejected: I want the app live, and building a server for accounts, codes, chat and storage is a second product.
- Supabase for auth only, Node for the rest. Rejected: two backends and two sets of users to keep in step.
- Call Supabase's HTTP API with `URLSession`. Rejected: I'd hand-roll session storage and token refresh, which the SDK already gets right.

## Consequences

- "Apple frameworks only" now has one exception: `supabase-swift`. Nothing else third-party without a new ADR.
- The project URL and publishable key live in a gitignored `Secrets.xcconfig`, read through `Info.plist`. The key ships inside the app anyway, so row-level security on every table is the real guard.
- Repositories call Supabase. Mocks stay for previews only.
- Supabase's built-in mailer only reaches the project team. Before the App Store build, sign-up mail needs a custom SMTP sender on a domain I own.
- The email templates must send `{{ .Token }}` (the six-digit code), not the magic link.
