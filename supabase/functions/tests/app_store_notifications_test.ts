import { assertEquals } from "jsr:@std/assert@1";
import { handleNotification, NotificationDeps } from "../app-store-notifications/handler.ts";

// Verification is mocked: a "JWS" here is "<header>.<base64 JSON>.<sig>", and
// signature "bad" fails like a forged one. The real chain check is
// _shared/apple_jws.ts, covered through verify_plus_apple_test.ts.
const fake = (payload: unknown, signature = "sig") =>
  `h.${btoa(JSON.stringify(payload)).replace(/=+$/, "")}.${signature}`;

const transaction = {
  originalTransactionId: "2000000100", transactionId: "2000000111", productId: "psstplus.unlock",
  bundleId: "app.psst", environment: "Production", appAppleId: 123, revocationDate: 1767000000000,
};
const notification = (type: string, tx: unknown = transaction, data: Record<string, unknown> = {}) => ({
  notificationType: type, notificationUUID: "uuid-1",
  data: { bundleId: "app.psst", environment: "Production", appAppleId: 123, signedTransactionInfo: fake(tx), ...data },
});

function deps(overrides: Partial<NotificationDeps> = {}) {
  const revoked: string[] = [];
  const d: NotificationDeps = {
    config: { bundleId: "app.psst", environments: ["Production", "Sandbox"], appAppleId: 123 },
    verifyJws: (jws) => {
      const [, body, signature] = jws.split(".");
      if (signature === "bad") return Promise.reject(new Error("Untrusted chain"));
      return Promise.resolve(JSON.parse(atob(body)));
    },
    revoke: (id) => {
      revoked.push(id);
      return Promise.resolve(2);
    },
    ...overrides,
  };
  return { d, revoked };
}

const post = (body: unknown, method = "POST") =>
  new Request("http://localhost/app-store-notifications", {
    method, headers: { "content-type": "application/json" },
    body: method === "POST" ? (typeof body === "string" ? body : JSON.stringify(body)) : undefined,
  });

Deno.test("a refund or revocation ends the purchase for every account holding it", async () => {
  for (const type of ["REFUND", "REVOKE", "DID_REVOKE"]) {
    const { d, revoked } = deps();
    const res = await handleNotification(post({ signedPayload: fake(notification(type)) }), d);
    assertEquals([res.status, await res.json()], [200, { ok: true, handled: true }], type);
    assertEquals(revoked, ["2000000100"]);
  }
  // Sandbox notifications (App Review, TestFlight) count on the production server too.
  const { d, revoked } = deps();
  const sandbox = notification("REFUND", { ...transaction, environment: "Sandbox" }, { environment: "Sandbox" });
  assertEquals((await handleNotification(post({ signedPayload: fake(sandbox) }), d)).status, 200);
  assertEquals(revoked, ["2000000100"]);
});

Deno.test("other verified notifications answer 200 and change nothing", async () => {
  for (const payload of [
    notification("TEST"),
    notification("REFUND_REVERSED"),
    notification("REFUND_DECLINED"),
    notification("CONSUMPTION_REQUEST"),
    notification("REFUND", { ...transaction, productId: "something.else" }),
    notification("REFUND", transaction, { signedTransactionInfo: undefined }),
  ]) {
    const { d, revoked } = deps();
    const res = await handleNotification(post({ signedPayload: fake(payload) }), d);
    assertEquals([res.status, await res.json()], [200, { ok: true, handled: false }], JSON.stringify(payload));
    assertEquals(revoked, []);
  }
});

Deno.test("a bad signature, another app or a wrong environment is refused with 400", async () => {
  for (const signedPayload of [
    fake(notification("REFUND"), "bad"),
    fake(notification("REFUND", transaction, { bundleId: "other.app" })),
    fake(notification("REFUND", transaction, { appAppleId: 999 })),
    fake(notification("REFUND", transaction, { environment: "Xcode" })),
    fake(notification("REFUND", transaction, { signedTransactionInfo: fake(transaction, "bad") })),
    fake(notification("REFUND", { ...transaction, bundleId: "other.app" })),
    fake(notification("REFUND", { ...transaction, environment: "Sandbox" })), // doesn't match the notification
    fake({ notificationType: "REFUND" }),
  ]) {
    const { d, revoked } = deps();
    const res = await handleNotification(post({ signedPayload }), d);
    assertEquals(res.status, 400);
    assertEquals(revoked, []);
  }
  // A Sandbox-only server takes no Production notifications.
  const { d, revoked } = deps({ config: { bundleId: "app.psst", environments: ["Sandbox"] } });
  assertEquals((await handleNotification(post({ signedPayload: fake(notification("REFUND")) }), d)).status, 400);
  assertEquals(revoked, []);
});

Deno.test("malformed requests, missing configuration and failed writes", async () => {
  const { d, revoked } = deps();
  assertEquals((await handleNotification(post(null, "GET"), d)).status, 405);
  assertEquals((await handleNotification(post("not json"), d)).status, 400);
  assertEquals((await handleNotification(post({}), d)).status, 400);
  assertEquals((await handleNotification(post({ signedPayload: "a.b" }), d)).status, 400);
  assertEquals(revoked, []);
  const unconfigured = deps({ config: null });
  assertEquals((await handleNotification(post({ signedPayload: fake(notification("REFUND")) }), unconfigured.d)).status, 503);
  const failing = deps({ revoke: () => Promise.reject(new Error("db down")) });
  assertEquals((await handleNotification(post({ signedPayload: fake(notification("REFUND")) }), failing.d)).status, 500,
    "Apple retries");
});
