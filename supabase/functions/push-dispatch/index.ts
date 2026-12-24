// Sends waiting notifications to phones through Firebase Cloud Messaging.
// The database calls it every 5 minutes with the header x-push-secret.
// Without FCM_SERVICE_ACCOUNT it only logs how many were waiting, and claims none.
// Settings: PUSH_SECRET, FCM_SERVICE_ACCOUNT (the JSON file's text). See docs/founder/SETUP.md.

type Row = { notification_id: string; token: string; title: string; body: string; target_type: string; target_id: string };
type Account = { client_email: string; private_key: string; project_id: string; token_uri: string };

const env = (k: string) => Deno.env.get(k) ?? "";
const reply = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

/** Compares hashes, so the time taken says nothing about the secret. */
async function same(a: string, b: string) {
  const [x, y] = await Promise.all([a, b].map(async (s) => new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s)))));
  return x.reduce((d, v, i) => d | (v ^ y[i]), 0) === 0;
}

async function rpc(name: string, args: unknown) {
  const key = env("SUPABASE_SERVICE_ROLE_KEY");
  const r = await fetch(`${env("SUPABASE_URL")}/rest/v1/rpc/${name}`, {
    method: "POST", headers: { apikey: key, Authorization: `Bearer ${key}`, "Content-Type": "application/json" }, body: JSON.stringify(args),
  });
  if (!r.ok) throw new Error(`${name}: ${r.status}`);
  return r.status === 204 ? null : await r.json();
}

const b64 = (d: Uint8Array | string) =>
  btoa(typeof d === "string" ? d : String.fromCharCode(...d)).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");

/** Trades the service account for a Google access token that lasts one hour. */
async function accessToken(a: Account) {
  const now = Math.floor(Date.now() / 1000);
  const claims = { iss: a.client_email, scope: "https://www.googleapis.com/auth/firebase.messaging", aud: a.token_uri, iat: now, exp: now + 3600 };
  const unsigned = `${b64(JSON.stringify({ alg: "RS256", typ: "JWT" }))}.${b64(JSON.stringify(claims))}`;
  const der = Uint8Array.from(atob(a.private_key.replace(/-----[^-]+-----|\s/g, "")), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey("pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"]);
  const sig = new Uint8Array(await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(unsigned)));
  const r = await fetch(a.token_uri, {
    method: "POST", body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion: `${unsigned}.${b64(sig)}` }),
  });
  if (!r.ok) throw new Error(`Google sign-in: ${r.status}`);
  return (await r.json()).access_token as string;
}

async function send(row: Row, a: Account, token: string): Promise<"sent" | "gone" | "failed"> {
  const url = `${env("FCM_URL") || "https://fcm.googleapis.com"}/v1/projects/${a.project_id}/messages:send`;
  const body = JSON.stringify({
    message: {
      fid: row.token,
      notification: { title: row.title, body: row.body },
      data: { target_type: row.target_type, target_id: row.target_id },
      android: { priority: "HIGH", notification: { channel_id: "campus" } },
    },
  });
  for (let attempt = 0; ; attempt++) {
    const r = await fetch(url, { method: "POST", headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" }, body });
    if (r.ok) return "sent";
    const text = await r.text();
    if (r.status === 404 || text.includes("UNREGISTERED")) return "gone"; // The app was removed from that phone.
    if ((r.status === 429 || r.status >= 500) && attempt === 0) {
      await new Promise((f) => setTimeout(f, 1000));
      continue;
    }
    console.error("FCM refused", r.status); // No names or tokens in the logs.
    return "failed";
  }
}

export async function handle(req: Request) {
  const secret = env("PUSH_SECRET");
  if (!secret || !(await same(req.headers.get("x-push-secret") ?? "", secret))) return reply(401, { error: "unauthorized" });
  if (!env("FCM_SERVICE_ACCOUNT")) {
    console.log("No Firebase key yet, so nothing was sent.");
    return reply(200, { configured: false });
  }
  const account = JSON.parse(env("FCM_SERVICE_ACCOUNT")) as Account;
  const token = await accessToken(account); // Before claiming: if Google is down, the rows wait for the next run.
  const count = { sent: 0, gone: 0, failed: 0 };
  for (let round = 0; round < 10; round++) {
    const rows = (await rpc("claim_push_batch", { p_limit: 100 })) as Row[];
    if (rows.length === 0) break;
    for (let i = 0; i < rows.length; i += 20) {
      await Promise.all(rows.slice(i, i + 20).map(async (row) => {
        const result = await send(row, account, token).catch(() => "failed" as const);
        count[result]++;
        if (result === "gone") await rpc("drop_device_token", { p_token: row.token });
      }));
    }
  }
  return reply(200, count);
}

Deno.serve(handle);
