# Auth routes by account status, and a reset ends at sign in

Every way into the app (launch, sign in, a verified code, a saved profile) asks the server `account_status()` and routes on the answer: `needs_profile` opens 1.7 Profile setup, `needs_password` opens 1.8 Create password, `ready` opens Chats. Once this device has seen an account as `ready` it remembers the id and skips the call, because `ready` never goes back. That's also what lets a ready account open offline.

The rules that hang off it:

- Sign-up is blocked only when the email has a finished account: verified, with a profile. An email that exists but isn't verified just gets a new code and carries on.
- 1.7 Profile setup has no back button. The email is verified by then, so going back would only send another code.
- A wrong password on an Unfinished account that never set one opens Forgot password: prove the email with a code, then set a password.
- Forgot password uses the recovery code, sets the new password, then signs out and opens Sign in. The spec (1.11) signs straight in; I want the user to type the new password once.
- Signing in with @username goes through the `sign-in` Edge Function, which swaps the username for the email on the server. The app never sees anyone's email. Email sign-ins go straight to Supabase.
- Sign out is local only and always clears the device, even offline.
- Delete account removes the avatar, then the user row (the profile goes with it through the cascade). App Store guideline 5.1.1(v) asks for it.

## Considered options

- An `onboarded` flag in user metadata. Rejected: the client can write its own metadata, and the profile row and password already say everything.
- Looking the email up from the app before signing in with a username. Rejected: anyone could turn usernames into emails.

## Consequences

- `email_has_account` and `login_needs_password` are callable without a session, so they tell anyone whether an email is registered or unfinished.
- Through the function, every @username sign-in shares the function's IP rate limit until IP forwarding is on.
- A user stuck on 1.7 can't leave sign-up until the profile is saved, except by closing the app.
