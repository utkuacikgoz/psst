import { isUuid, json, refusal } from "../_shared/http.ts";
import { PushStatus } from "../_shared/deliver.ts";

export interface SendSignalResult {
  id: string;
  created_at: string;
  push_status: PushStatus;
  duplicate: boolean;
}

export interface SendSignalDeps {
  /** Calls public.send_signal as the caller (their JWT), so the database authorizes it. */
  sendSignal(
    authorization: string,
    args: { p_event_id: string; p_connection_id: string; p_effect_id: string; p_doodle?: unknown; p_prompt?: number },
  ): Promise<{ data: SendSignalResult | null; error: { message: string } | null; status: number }>;
  deliver(eventId: string): Promise<PushStatus>;
  /**
   * Keeps work running after the response is sent (EdgeRuntime.waitUntil). With it,
   * the sender gets their answer as soon as the signal is stored and the push hand-off
   * to Apple happens afterwards, so "sending" doesn't wait on APNs.
   */
  background?(work: Promise<unknown>): void;
  /** Milliseconds since 1970 (tests pass a fixed clock). */
  now?(): number;
}

/** A push still "pending" this long after the signal was stored was never attempted (or its attempt died). */
export const PENDING_RETRY_MS = 30_000;

/**
 * Whether a duplicate's push should be tried again: it failed, or it is still
 * pending long after the signal was stored. A pending push from the last few
 * seconds is the first request's hand-off still running.
 */
export function needsDelivery(data: SendSignalResult, nowMs: number): boolean {
  if (data.push_status === "failed") return true;
  if (data.push_status !== "pending") return false;
  const created = Date.parse(data.created_at);
  return !Number.isFinite(created) || nowMs - created >= PENDING_RETRY_MS;
}

/** What public.send_signal refuses with, which the app (and the smoke test) act on. */
export const SEND_ERRORS: ReadonlySet<string> = new Set([
  "not_authenticated",
  "invalid_event_id",
  "not_connected",
  "effect_unavailable",
  "invalid_doodle",
  "super_daily_limit",
  "rate_limited",
]);

/** The daily doodle prompt's number (1.0.13, 1A): a whole number from 0 to 999. */
export function isPrompt(value: unknown): value is number {
  return typeof value === "number" && Number.isInteger(value) && value >= 0 && value <= 999;
}

/**
 * POST { event_id, connection_id, effect_id } with the user's bearer token.
 * 200 means the server accepted and stored the signal. push_status reports the
 * APNs hand-off only and must never be shown as delivery; when the hand-off runs
 * in the background it is the stored status at answer time (usually "pending").
 */
export async function handleSendSignal(req: Request, deps: SendSignalDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const authorization = req.headers.get("authorization");
  if (!authorization?.toLowerCase().startsWith("bearer ")) {
    return json({ error: "not_authenticated" }, 401);
  }

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_body" }, 400);
  }
  const { event_id, connection_id, effect_id, doodle, prompt } = body ?? {};
  if (!isUuid(event_id) || !isUuid(connection_id) || typeof effect_id !== "string" ||
      (doodle !== undefined && !Array.isArray(doodle)) ||
      (prompt !== undefined && prompt !== null && !isPrompt(prompt))) {
    return json({ error: "invalid_body" }, 400);
  }

  // A doodle's strokes; the database checks their shape and size. A doodle that
  // answers the daily prompt (1.0.13, 1A) carries the prompt's number.
  const { data, error, status } = await deps.sendSignal(authorization, {
    p_event_id: event_id,
    p_connection_id: connection_id,
    p_effect_id: effect_id,
    ...(doodle !== undefined ? { p_doodle: doodle } : {}),
    ...(isPrompt(prompt) ? { p_prompt: prompt } : {}),
  });
  if (error || !data) return refusal(error, status, SEND_ERRORS, "send_failed");

  // A retry with the same event id gets the stored answer. Its push is tried again
  // only if it failed or was never attempted, so repeating an id can't re-push.
  if (data.duplicate && !needsDelivery(data, deps.now?.() ?? Date.now())) return json(data, 200);

  if (deps.background) {
    // The signal is stored and visible in the recipient's in-app inbox either way.
    deps.background(deps.deliver(data.id).catch((err) => {
      // Nobody awaits this, so say what went wrong in the function logs (no names or tokens).
      console.error("background push failed", data.id, err instanceof Error ? err.message : String(err));
      return "failed" as const;
    }));
    return json(data, 200);
  }

  let pushStatus: PushStatus = data.push_status;
  try {
    pushStatus = await deps.deliver(data.id);
  } catch {
    // The signal is stored and visible in the recipient's in-app inbox either way.
    pushStatus = "failed";
  }
  return json({ ...data, push_status: pushStatus }, 200);
}
