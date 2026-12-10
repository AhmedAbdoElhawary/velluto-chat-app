# Sign in with Apple replaces phone sign-in

Superseded by [ADR 0003](0003-email-code-and-password.md).

Figma moved onboarding from a phone number and a six-digit code (old 1.5 and 1.6) to one "Continue with Apple" screen, and people find each other by @username instead of by number. The phone page, the code page, `CodeBoxes` and `PhoneFormat` are deleted, not kept switched off, because git keeps them and dead screens still cost reviews. Profile setup (1.7) is now pushed on the auth stack, so it gets a back button to 1.5.

v1 uses a custom pearl `PrimaryButton` with the `apple.logo` symbol, not the system `SignInWithAppleButton`. The system button needs the Sign in with Apple capability, a paid team and an Apple ID on the Simulator, and its white style is pure `#FFFFFF`, which breaks the monochrome rule. A custom button is allowed by the HIG as long as it keeps the logo, the title and the proportions.

## Considered options

- Keep phone sign-in next to Apple. Rejected: two auth flows on mock data for no user.
- The system `SignInWithAppleButton` now. Rejected for v1: it can't run without the paid capability, and the backend isn't here to take the credential.

## Consequences

- The Account is identified by the Apple ID, and the Username is how people find each other.
- When the backend lands, the button runs a real `ASAuthorizationAppleIDProvider` request behind `MockAuthRepository`'s protocol, and the Terms and Privacy links need real URLs.
