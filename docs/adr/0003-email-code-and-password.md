# Email, code and password replace Sign in with Apple

Supersedes [ADR 0002](0002-sign-in-with-apple.md).

Sign-up is now: email (1.5) → six-digit code from the email (1.6) → profile with @username (1.7) → password (1.8). Sign in (1.9) takes an email or @username plus the password. Forgot password (1.10) sends a code to the email, reuses 1.6, then sets a new password (1.11). The email is verified before the @username is picked, so every Account has an email that works for a reset. Auth runs on Supabase Auth: the code is its email OTP, and the password is set on the verified user.

## Considered options

- Keep Sign in with Apple. Rejected: it needs the paid program to even test, it can't be tried from Postman, and there's no sign in by @username.
- Email code only, no password. Rejected: I want people to sign in with their @username and a password.

## Consequences

- The Account is identified by its verified email. The Username is still how people find each other.
- Supabase's built-in mail only reaches the project team, so real users need a custom SMTP sender, and that sender needs a domain I own.
- Supabase signs in by email only, so sign in by @username needs a small server function that finds the email for the username. It must not hand the email back to the app.
- No social login is offered, so App Store guideline 4.8 doesn't require Sign in with Apple.
- `AppleSignInPage` and the `signIn.*` strings are replaced, and the Terms and Privacy links still need real URLs.
