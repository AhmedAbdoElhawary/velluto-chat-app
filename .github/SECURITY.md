# Security

Please don't open a public issue for a security problem. [Report it privately here](https://github.com/AhmedAbdoElhawary/velluto-chat-app/security/advisories/new), so only you and I can see it.

Tell me:

- what someone could do with it
- the steps to make it happen
- the commit you tested

I work on this alone, so give me a few days to answer. I'll tell you when it's fixed, and credit you if you want.

Only the latest code on `main` gets fixes.

## What I care about most

- reading or changing a chat you're not in
- getting around the row-level security on a table
- finding someone's email from their @username
- signing in as someone else

## Good to know

- The Supabase publishable key ships inside the app, so finding it isn't a problem. Row-level security is what protects the data.
- Messages are not end-to-end encrypted.
- Please test on your own Supabase project, not on other people's accounts.
