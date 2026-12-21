import { ApnsEnvironment, ApnsResult, classify } from "./apns.ts";
import { localizedAlert } from "./localize.ts";

export type PushStatus = "pending" | "accepted" | "failed" | "no_devices";

export interface PushTargets {
  event_id: string;
  connection_id: string;
  effect_id: string;
  /** Both people pssted within 10 seconds (server time). Optional for older databases. */
  same_moment?: boolean;
  /** The recipient's chosen sound file, bundled in the app (Psst+). */
  sound?: string;
  push_status: PushStatus;
  sender_name: string;
  /** The sender's Psst+ word for a plain Psst ("boop"); null or absent = "Psst". */
  word?: string | null;
  tokens: { token: string; environment: ApnsEnvironment }[];
  /** The recipient's app build; 52+ (1.0.12) shows the doodle line in its own language. */
  app_build?: number | null;
}

export interface DeliverDeps {
  pushTargets(eventId: string): Promise<PushTargets | null>;
  recordPushResult(eventId: string, status: PushStatus, invalidTokens: string[]): Promise<void>;
  sendPush(
    token: string,
    environment: ApnsEnvironment,
    payload: unknown,
    options: { apnsId: string; expiresAt: number; collapseId: string },
  ): Promise<ApnsResult>;
  nowSeconds(): number;
  /** Waits before the one retry (tests pass a no-op). */
  sleep?(ms: number): Promise<void>;
}

/** APNs is briefly overloaded or failing: worth one more try. */
export function isTransient(result: ApnsResult): boolean {
  return result.status === 429 || result.status >= 500;
}

const EFFECT_TITLES: Record<string, string> = {
  psst: "Psst",
  super_psst: "Super Psst",
  doodle: "drew you something ✎",
};

/** A signal is a moment, not a message: undelivered pushes are dropped after an hour. */
export const PUSH_LIFETIME_SECONDS = 60 * 60;

/** The sender's name comes first; the app shows the effect when opened. */
export function buildPayload(targets: PushTargets) {
  return {
    aps: {
      // "Psst", "Super Psst" and a Psst+ word stay as they are; the doodle line is translated.
      alert: localizedAlert(
        {
          title: targets.sender_name,
          body: (targets.effect_id === "psst" && targets.word) || (EFFECT_TITLES[targets.effect_id] ?? "Signal"),
        },
        targets.effect_id === "doodle" ? { body: { key: EFFECT_TITLES.doodle } } : null,
        targets.app_build,
      ),
      // Bundled in the app (Psst/psst.wav). iOS falls back to the default
      // sound if the file is missing; silent mode and Focus still apply.
      sound: targets.sound ?? "psst.wav",
      category: "SIGNAL",
      "thread-id": targets.connection_id,
    },
    psst: {
      event_id: targets.event_id,
      connection_id: targets.connection_id,
      // Keep a routing ID every app version knows, so older ones can still psst
      // back; the flags say what it really was.
      effect_id: targets.effect_id === "super_psst" || targets.effect_id === "doodle" ? "psst" : targets.effect_id,
      super_psst: targets.effect_id === "super_psst",
      doodle: targets.effect_id === "doodle",
      same_moment: targets.same_moment ?? false,
      ...(targets.word ? { word: targets.word } : {}),
    },
  };
}

/**
 * Sends one alert per registered device of the recipient.
 * "accepted" means APNs accepted at least one request. It is not proof that a
 * device received or displayed anything; only the recipient's ack_signals is.
 * Safe to call again for the same event: an event APNs already accepted is not re-pushed.
 */
export async function deliver(eventId: string, deps: DeliverDeps): Promise<PushStatus> {
  const targets = await deps.pushTargets(eventId);
  if (!targets) return "failed";
  if (targets.push_status === "accepted") return "accepted";

  if (targets.tokens.length === 0) {
    await deps.recordPushResult(eventId, "no_devices", []);
    return "no_devices";
  }

  const payload = buildPayload(targets);
  const expiresAt = deps.nowSeconds() + PUSH_LIFETIME_SECONDS;
  const outcomes = await Promise.all(
    targets.tokens.map(async ({ token, environment }) => {
      try {
        // apns-id only matches errors to requests; the collapse ID makes a retry that
        // APNs had in fact accepted replace the first banner instead of adding a second.
        const options = { apnsId: eventId, expiresAt, collapseId: eventId };
        let result = await deps.sendPush(token, environment, payload, options);
        if (isTransient(result)) {
          await (deps.sleep ?? ((ms) => new Promise((r) => setTimeout(r, ms))))(1000);
          result = await deps.sendPush(token, environment, payload, options);
        }
        return { token, outcome: classify(result) };
      } catch {
        return { token, outcome: "failed" as const };
      }
    }),
  );

  const invalid = outcomes.filter((o) => o.outcome === "invalid_token").map((o) => o.token);
  let status: PushStatus;
  if (outcomes.some((o) => o.outcome === "accepted")) status = "accepted";
  else if (invalid.length === outcomes.length) status = "no_devices";
  else status = "failed";

  await deps.recordPushResult(eventId, status, invalid);
  return status;
}
