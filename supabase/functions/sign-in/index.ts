import { createClient } from "npm:@supabase/supabase-js@2";

const url = Deno.env.get("SUPABASE_URL")!;
const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
// TODO(ahmed): create a secret API key, save it as the SB_SECRET_KEY function secret and turn on auth IP forwarding, or every @username sign-in shares one ip limit (bursts of 30, then 1800 an hour)
const secretKey = Deno.env.get("SB_SECRET_KEY");

Deno.serve(async (req) => {
  const { username, password } = await req.json().catch(() => ({}));
  if (typeof username !== "string" || typeof password !== "string") {
    return wrongDetails();
  }

  const { data: email } = await admin.rpc("email_for_username", { username });
  if (!email) return wrongDetails();

  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    apikey: secretKey ?? Deno.env.get("SUPABASE_ANON_KEY")!,
  };
  const ip = req.headers.get("x-forwarded-for")?.split(",")[0].trim();
  if (secretKey && ip) headers["Sb-Forwarded-For"] = ip;

  const res = await fetch(`${url}/auth/v1/token?grant_type=password`, {
    method: "POST",
    headers,
    body: JSON.stringify({ email, password }),
  });
  if (!res.ok) {
    return new Response(await res.text(), {
      status: res.status,
      headers: { "Content-Type": "application/json" },
    });
  }

  // only the tokens go back, the user object in the response carries the email
  const session = await res.json();
  return Response.json({
    access_token: session.access_token,
    refresh_token: session.refresh_token,
  });
});

// same answer as a wrong password, so nobody learns which usernames exist
function wrongDetails() {
  return Response.json({ error_code: "invalid_credentials" }, { status: 400 });
}
