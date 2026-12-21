import { json, refusal } from "../_shared/http.ts";
import { ApnsEnvironment, ApnsResult, classify } from "../_shared/apns.ts";
import { localizedAlert } from "../_shared/localize.ts";

export interface AcceptResult {
  status: "accepted" | "already_connected";
  connection_id: string;
}

export interface JoinedTargets {
  connection_id: string;
  joiner_name: string;
  /** They joined through your Psst (5A): the push says so. */
  held_psst?: boolean;
  /** …and it held a drawing (doodle as the invite, 18 Oct 2026). */
  held_doodle?: boolean;
  sound?: string;
  tokens: { token: string; environment: ApnsEnvironment }[];
  /** The inviter's app build; 52+ (1.0.12) reads it in its own language. */
  app_build?: number | null;
}

export interface AcceptInviteDeps {
  /** Calls public.accept_invite as the caller (their JWT), so the database authorizes it. */
  acceptInvite(
    authorization: string,
    code: string,
  ): Promise<{ data: AcceptResult | null; error: { message: string } | null; status: number }>;
  joinedTargets(connectionId: string): Promise<JoinedTargets | null>;
  removeTokens(tokens: string[]): Promise<void>;
  sendPush(
    token: string,
    environment: ApnsEnvironment,
    payload: unknown,
    options: { apnsId: string; expiresAt: number },
  ): Promise<ApnsResult>;
  nowSeconds(): number;
}

/**
 * What public.accept_invite refuses with. The app reads invite_* (and falls back
 * to the plain RPC only on a 404 that isn't one); the rest show its generic message.
 */
export const ACCEPT_ERRORS: ReadonlySet<string> = new Set([
  "not_authenticated",
  "profile_required",
  "invite_invalid",
  "invite_own",
  "invite_used",
  "invite_revoked",
  "invite_expired",
  "too_many_attempts",
]);

/** A day is plenty: after that, they'll see the person on home anyway. */
export const JOINED_PUSH_LIFETIME_SECONDS = 24 * 60 * 60;

/** The joiner's name and what to do next. Opening it shows the J2 welcome in the app. */
export function buildJoinedPayload(targets: JoinedTargets) {
  return {
    aps: {
      alert: localizedAlert(
        {
          title: `${targets.joiner_name} is in`,
          body: targets.held_doodle
            ? `${targets.joiner_name} got your doodle and joined. Tap to psst them.`
            : targets.held_psst
            ? `${targets.joiner_name} got your Psst and joined. Tap to psst them.`
            : "Tap to send your first Psst",
        },
        {
          title: { key: "%@ is in", args: [targets.joiner_name] },
          body: targets.held_doodle
            ? { key: "%@ got your doodle and joined. Tap to psst them.", args: [targets.joiner_name] }
            : targets.held_psst
            ? { key: "%@ got your Psst and joined. Tap to psst them.", args: [targets.joiner_name] }
            : { key: "Tap to send your first Psst" },
        },
        targets.app_build,
      ),
      sound: targets.sound ?? "psst.wav",
      "thread-id": targets.connection_id,
    },
    psst: { connection_id: targets.connection_id, joined: true },
  };
}

/**
 * POST { code } with the user's bearer token. Accepts the invite exactly as the
 * accept_invite RPC does, then tells the inviter once, on a fresh acceptance.
 * The push is best effort: acceptance never fails because of it.
 */
export async function handleAcceptInvite(req: Request, deps: AcceptInviteDeps): Promise<Response> {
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
  const code = body?.code;
  if (typeof code !== "string" || code.length === 0 || code.length > 64) {
    return json({ error: "invalid_body" }, 400);
  }

  const { data, error, status } = await deps.acceptInvite(authorization, code);
  if (error || !data) return refusal(error, status, ACCEPT_ERRORS, "accept_failed");

  if (data.status === "accepted") {
    try {
      await notifyInviter(data.connection_id, deps);
    } catch {
      // They'll still see the new person on home.
    }
  }
  return json(data, 200);
}

async function notifyInviter(connectionId: string, deps: AcceptInviteDeps) {
  const targets = await deps.joinedTargets(connectionId);
  if (!targets || targets.tokens.length === 0) return;
  const payload = buildJoinedPayload(targets);
  const expiresAt = deps.nowSeconds() + JOINED_PUSH_LIFETIME_SECONDS;
  const invalid: string[] = [];
  await Promise.all(targets.tokens.map(async ({ token, environment }) => {
    try {
      const result = await deps.sendPush(token, environment, payload, { apnsId: connectionId, expiresAt });
      if (classify(result) === "invalid_token") invalid.push(token);
    } catch {
      // Best effort.
    }
  }));
  if (invalid.length > 0) await deps.removeTokens(invalid);
}
