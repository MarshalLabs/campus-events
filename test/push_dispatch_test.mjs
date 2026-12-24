// Runs the real push function against the local database and a fake Google.
//   node test/push_dispatch_test.mjs
import assert from "node:assert";
import { execFileSync } from "node:child_process";
import { generateKeyPairSync, createVerify } from "node:crypto";
import { createServer } from "node:http";

const sql = (q) => execFileSync("psql", ["-XqAt", "-v", "ON_ERROR_STOP=1", "postgresql://postgres:postgres@127.0.0.1:54322/postgres", "-c", q]).toString().trim();
const { publicKey, privateKey } = generateKeyPairSync("rsa", { modulusLength: 2048 });
const messages = [];
let busyOnce = true;
const google = createServer((req, res) => {
  let body = "";
  req.on("data", (c) => (body += c)).on("end", () => {
    if (req.url === "/token") {
      const [h, c, s] = new URLSearchParams(body).get("assertion").split(".");
      assert(createVerify("RSA-SHA256").update(`${h}.${c}`).verify(publicKey, Buffer.from(s, "base64url")), "signature");
      return res.end(JSON.stringify({ access_token: "ya-test" }));
    }
    assert.equal(req.headers.authorization, "Bearer ya-test");
    assert.equal(req.url, "/v1/projects/demo/messages:send");
    const m = JSON.parse(body).message;
    if (m.fid === "test-gone") { res.statusCode = 404; return res.end('{"error":{"status":"NOT_FOUND"}}'); }
    if (busyOnce) { busyOnce = false; res.statusCode = 503; return res.end("{}"); }
    messages.push(m);
    res.end("{}");
  });
});
await new Promise((r) => google.listen(0, "127.0.0.1", r));
const base = `http://127.0.0.1:${google.address().port}`;
const env = { SUPABASE_URL: "http://127.0.0.1:54321", SUPABASE_SERVICE_ROLE_KEY: process.env.SERVICE_KEY, PUSH_SECRET: "s3cret", FCM_URL: base };
globalThis.Deno = { env: { get: (k) => env[k] }, serve() {} };
const { handle } = await import("../supabase/functions/push-dispatch/index.ts");
const call = (secret) => handle(new Request("http://x", { method: "POST", headers: secret ? { "x-push-secret": secret } : {} }));

const user = sql("select id from profiles where student_number = '900000001'");
const waiting = () => sql("select count(*) from notifications where title = 'push test' and push_sent_at is null");
// Other waiting notifications have no phone, so claiming them would change nothing but their sent time. Keep it.
sql("create table if not exists private.push_test_keep as select id from public.notifications where push_sent_at is null");
try {
  sql(`insert into device_tokens (user_id, token, platform) values ('${user}','test-ok','android'),('${user}','test-gone','android')`);
  sql(`insert into notifications (user_id, type, title, body, target_type, target_id) values ('${user}','reminder','push test','body','event','e0000000-0000-4000-8000-000000000001')`);
  assert.equal((await call()).status, 401);
  assert.equal((await call("wrong")).status, 401);
  assert.deepEqual(await (await call("s3cret")).json(), { configured: false });
  assert.equal(waiting(), "1", "nothing is claimed without a key");
  env.FCM_SERVICE_ACCOUNT = JSON.stringify({ client_email: "a@b", project_id: "demo", token_uri: `${base}/token`, private_key: privateKey.export({ type: "pkcs8", format: "pem" }) });
  assert.deepEqual(await (await call("s3cret")).json(), { sent: 1, gone: 1, failed: 0 });
  assert.equal(messages[0].fid, "test-ok");
  assert.deepEqual(messages[0].data, { target_type: "event", target_id: "e0000000-0000-4000-8000-000000000001" });
  assert.equal(sql("select count(*) from device_tokens where token = 'test-gone'"), "0", "a removed app is forgotten");
  assert.deepEqual(await (await call("s3cret")).json(), { sent: 0, gone: 0, failed: 0 }, "never sent twice");
  console.log("push function: all checks passed");
} finally {
  sql("delete from notifications where title = 'push test'; delete from device_tokens where token like 'test-%'; update notifications set push_sent_at = null where id in (select id from private.push_test_keep); drop table private.push_test_keep");
  google.close();
}
