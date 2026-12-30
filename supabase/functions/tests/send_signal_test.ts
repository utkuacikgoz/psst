import { assertEquals } from "jsr:@std/assert@1";
import { handleSendSignal, SendSignalDeps } from "../send-signal/handler.ts";
import { PushStatus } from "../_shared/deliver.ts";

const BODY = {
  event_id: "11111111-1111-4111-8111-111111111111",
  connection_id: "22222222-2222-4222-8222-222222222222",
  effect_id: "psst",
};

function request(body: unknown, auth: string | null = "Bearer user-jwt", method = "POST") {
  const headers: Record<string, string> = { "content-type": "application/json" };
  if (auth) headers.authorization = auth;
  return new Request("http://localhost/send-signal", {
    method,
    headers,
    body: method === "POST" ? JSON.stringify(body) : undefined,
  });
}

function deps(overrides: Partial<SendSignalDeps> = {}) {
  const calls: { auth: string; args: unknown }[] = [];
  const d: SendSignalDeps = {
    sendSignal: (auth, args) => {
      calls.push({ auth, args });
      return Promise.resolve({
        data: { id: BODY.event_id, created_at: "2026-09-24T00:00:00Z", push_status: "pending", duplicate: false },
        error: null,
        status: 200,
      });
    },
    deliver: () => Promise.resolve("accepted"),
    ...overrides,
  };
  return { d, calls };
}

Deno.test("forwards the caller's own token and reports push status separately", async () => {
  const { d, calls } = deps();
  const res = await handleSendSignal(request(BODY), d);
  assertEquals(res.status, 200);
  assertEquals(await res.json(), {
    id: BODY.event_id,
    created_at: "2026-09-24T00:00:00Z",
    push_status: "accepted",
    duplicate: false,
  });
  assertEquals(calls, [{
    auth: "Bearer user-jwt",
    args: { p_event_id: BODY.event_id, p_connection_id: BODY.connection_id, p_effect_id: "psst" },
  }]);
});

Deno.test("rejects missing auth, wrong method and malformed bodies without calling the database", async () => {
  const { d, calls } = deps();
  assertEquals((await handleSendSignal(request(BODY, null), d)).status, 401);
  assertEquals((await handleSendSignal(request(BODY, "Bearer x", "GET"), d)).status, 405);
  assertEquals((await handleSendSignal(request({ ...BODY, event_id: "nope" }), d)).status, 400);
  assertEquals((await handleSendSignal(request({ ...BODY, effect_id: 3 }), d)).status, 400);
  assertEquals(calls.length, 0);
});

Deno.test("database refusals pass through with their status and do not push", async () => {
  let delivered = false;
  const { d } = deps({
    sendSignal: () => Promise.resolve({ data: null, error: { message: "not_connected" }, status: 403 }),
    deliver: () => {
      delivered = true;
      return Promise.resolve("accepted");
    },
  });
  const res = await handleSendSignal(request(BODY), d);
  assertEquals(res.status, 403);
  assertEquals(await res.json(), { error: "not_connected" });
  assertEquals(delivered, false);
});

Deno.test("a push failure still returns the stored signal", async () => {
  const { d } = deps({ deliver: () => Promise.reject(new Error("apns down")) });
  const res = await handleSendSignal(request(BODY), d);
  assertEquals(res.status, 200);
  assertEquals((await res.json()).push_status, "failed");
});

Deno.test("with background work, answers once stored and hands the push off afterwards", async () => {
  let release!: (status: "accepted") => void;
  const pushed = new Promise<"accepted">((resolve) => (release = resolve));
  const queued: Promise<unknown>[] = [];
  const { d } = deps({ deliver: () => pushed, background: (work) => queued.push(work) });
  const res = await handleSendSignal(request(BODY), d);
  assertEquals(res.status, 200);
  assertEquals((await res.json()).push_status, "pending");
  assertEquals(queued.length, 1);
  release("accepted");
  assertEquals(await queued[0], "accepted");
});

Deno.test("a background push failure is contained", async () => {
  const queued: Promise<unknown>[] = [];
  const { d } = deps({ deliver: () => Promise.reject(new Error("apns down")), background: (work) => queued.push(work) });
  const res = await handleSendSignal(request(BODY), d);
  assertEquals(res.status, 200);
  assertEquals(await queued[0], "failed");
});

Deno.test("a database refusal queues no background push", async () => {
  const queued: Promise<unknown>[] = [];
  const { d } = deps({
    sendSignal: () => Promise.resolve({ data: null, error: { message: "not_connected" }, status: 403 }),
    background: (work) => queued.push(work),
  });
  assertEquals((await handleSendSignal(request(BODY), d)).status, 403);
  assertEquals(queued.length, 0);
});

Deno.test("passes a doodle's strokes through and rejects a malformed one", async () => {
  const { d, calls } = deps();
  const strokes = [[[0.2, 0.3], [0.5, 0.8]]];
  assertEquals((await handleSendSignal(request({ ...BODY, effect_id: "doodle", doodle: strokes }), d)).status, 200);
  assertEquals((calls[0].args as Record<string, unknown>).p_doodle, strokes);
  assertEquals((await handleSendSignal(request({ ...BODY, doodle: "heart" }), d)).status, 400);
  assertEquals("p_doodle" in (calls[0].args as Record<string, unknown>), true);
  const plain = deps();
  await handleSendSignal(request(BODY), plain.d);
  assertEquals("p_doodle" in (plain.calls[0].args as Record<string, unknown>), false, "plain sends stay three arguments");
});

Deno.test("only the codes the app knows pass through; anything else is a fixed send_failed", async () => {
  const errors: unknown[][] = [];
  const original = console.error;
  console.error = (...args: unknown[]) => errors.push(args);
  try {
    for (const [message, status] of [["rate_limited", 429], ["super_daily_limit", 409], ["invalid_doodle", 422],
      ["effect_unavailable", 403], ["invalid_event_id", 422]] as const) {
      const { d } = deps({ sendSignal: () => Promise.resolve({ data: null, error: { message }, status }) });
      const res = await handleSendSignal(request(BODY), d);
      assertEquals([res.status, await res.json()], [status, { error: message }]);
    }
    for (const [message, status] of [
      ['duplicate key value violates unique constraint "signal_events_pkey"', 409],
      ["canceling statement due to statement timeout", 500],
      ["not_connected", 200],
      ["", 0],
    ] as const) {
      const { d } = deps({ sendSignal: () => Promise.resolve({ data: null, error: { message }, status }) });
      const res = await handleSendSignal(request(BODY), d);
      assertEquals([res.status, await res.json()], [500, { error: "send_failed" }]);
    }
    assertEquals(errors.length, 4, "each unknown refusal is logged for the function logs");
    assertEquals(errors[0][2], 'duplicate key value violates unique constraint "signal_events_pkey"');
  } finally {
    console.error = original;
  }
});

Deno.test("an expired or bad token stays a 401, so the app refreshes its session", async () => {
  const { d } = deps({ sendSignal: () => Promise.resolve({ data: null, error: { message: "JWT expired" }, status: 401 }) });
  const res = await handleSendSignal(request(BODY), d);
  assertEquals([res.status, await res.json()], [401, { error: "not_authenticated" }]);
});

Deno.test("passes a doodle's prompt number through and rejects a bad one (1.0.13, 1A)", async () => {
  const strokes = [[[0.2, 0.3], [0.5, 0.8]]];
  const { d, calls } = deps();
  for (const prompt of [0, 17, 999]) {
    assertEquals((await handleSendSignal(request({ ...BODY, effect_id: "doodle", doodle: strokes, prompt }), d)).status, 200);
  }
  assertEquals(calls.map((c) => (c.args as Record<string, unknown>).p_prompt), [0, 17, 999]);
  for (const prompt of [-1, 1000, 2.5, "3", true, [1], {}]) {
    const bad = deps();
    const res = await handleSendSignal(request({ ...BODY, effect_id: "doodle", doodle: strokes, prompt }), bad.d);
    assertEquals(res.status, 400, `prompt ${JSON.stringify(prompt)}`);
    assertEquals(await res.json(), { error: "invalid_body" });
    assertEquals(bad.calls.length, 0);
  }
  const without = deps();
  await handleSendSignal(request({ ...BODY, effect_id: "doodle", doodle: strokes }), without.d);
  await handleSendSignal(request({ ...BODY, effect_id: "doodle", doodle: strokes, prompt: null }), without.d);
  for (const call of without.calls) {
    assertEquals("p_prompt" in (call.args as Record<string, unknown>), false, "no prompt, no argument (old apps)");
  }
});

Deno.test("a repeated event id returns the stored result and re-pushes only a failed or never-tried push", async () => {
  const created = "2026-09-24T00:00:00Z";
  const at = (seconds: number) => Date.parse(created) + seconds * 1000;
  const cases: [string, number, boolean][] = [
    ["accepted", 3600, false],
    ["no_devices", 3600, false],
    ["pending", 5, false], // the first request's hand-off is still running
    ["pending", 60, true], // never attempted
    ["failed", 5, true],
  ];
  for (const [stored, seconds, expectPush] of cases) {
    for (const background of [false, true]) {
      let pushes = 0;
      const { d } = deps({
        sendSignal: () => Promise.resolve({
          data: { id: BODY.event_id, created_at: created, push_status: stored as PushStatus, duplicate: true },
          error: null,
          status: 200,
        }),
        deliver: () => {
          pushes++;
          return Promise.resolve("accepted");
        },
        background: background ? (work) => void work : undefined,
        now: () => at(seconds),
      });
      const res = await handleSendSignal(request(BODY), d);
      assertEquals(res.status, 200);
      const body = await res.json();
      assertEquals(body.duplicate, true);
      assertEquals(pushes, expectPush ? 1 : 0, `${stored} after ${seconds}s (background ${background})`);
      if (!expectPush) assertEquals(body.push_status, stored, "the stored result");
    }
  }
});
