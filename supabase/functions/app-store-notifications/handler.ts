import { json } from "../_shared/http.ts";

export type AppleEnvironment = "Production" | "Sandbox";

/** The decoded App Store Server Notification V2 (only what's used here). */
interface NotificationPayload {
  notificationType?: string;
  subtype?: string;
  notificationUUID?: string;
  data?: {
    bundleId?: string;
    environment?: string;
    appAppleId?: number;
    signedTransactionInfo?: string;
  };
}

interface TransactionPayload {
  originalTransactionId?: string;
  productId?: string;
  bundleId?: string;
  environment?: string;
  appAppleId?: number;
}

export interface NotificationConfig {
  bundleId: string;
  /** Environments whose notifications count (Production also takes Sandbox, like verify-plus). */
  environments: AppleEnvironment[];
  /** Production notifications name the app; checked when given. */
  appAppleId?: number;
}

export interface NotificationDeps {
  /** Null when the server isn't configured: fail closed, Apple retries. */
  config: NotificationConfig | null;
  /** Apple's certificate chain and ES256 signature (the same check verify-plus uses); throws if not Apple's. */
  verifyJws(jws: string): Promise<unknown>;
  /** Ends the purchase for every account holding it; returns how many did. */
  revoke(originalTransactionId: string): Promise<number>;
}

/** Notifications that take a purchase back. DID_REVOKE is the older (V1) name. */
export const REVOKING: ReadonlySet<string> = new Set(["REFUND", "REVOKE", "DID_REVOKE"]);
export const PRODUCT_ID = "psstplus.unlock";

function isJws(value: unknown): value is string {
  return typeof value === "string" && value.length <= 100_000 && value.split(".").length === 3;
}

function expected(
  item: { bundleId?: string; environment?: string; appAppleId?: number },
  config: NotificationConfig,
): boolean {
  if (item.bundleId !== config.bundleId) return false;
  if (!config.environments.includes(item.environment as AppleEnvironment)) return false;
  if (item.environment === "Production" && config.appAppleId !== undefined && item.appAppleId !== undefined &&
      item.appAppleId !== config.appAppleId) {
    return false;
  }
  return true;
}

/**
 * App Store Server Notifications V2: POST {"signedPayload": "<JWS>"}, from Apple,
 * without a user token. 200 for every verified notification (also ones that change
 * nothing), 400 when it isn't Apple's or isn't for this app, 503/500 when it
 * couldn't be handled (Apple retries).
 */
export async function handleNotification(req: Request, deps: NotificationDeps): Promise<Response> {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  let signed: unknown;
  try { signed = (await req.json())?.signedPayload; } catch { return json({ error: "invalid_body" }, 400); }
  if (!isJws(signed)) return json({ error: "invalid_body" }, 400);
  const config = deps.config;
  if (!config) {
    console.error("app-store-notifications not configured");
    return json({ error: "not_configured" }, 503);
  }

  let notification: NotificationPayload;
  try { notification = await deps.verifyJws(signed) as NotificationPayload; }
  catch { return json({ error: "invalid_signature" }, 400); }
  const data = notification?.data;
  if (!data || !expected(data, config)) return json({ error: "invalid_signature" }, 400);

  const type = notification.notificationType ?? "";
  if (!REVOKING.has(type)) return json({ ok: true, handled: false }, 200);

  if (!isJws(data.signedTransactionInfo)) {
    console.error("app-store-notifications: no transaction", type, notification.notificationUUID);
    return json({ ok: true, handled: false }, 200);
  }
  let transaction: TransactionPayload;
  try { transaction = await deps.verifyJws(data.signedTransactionInfo) as TransactionPayload; }
  catch { return json({ error: "invalid_signature" }, 400); }
  if (!transaction || !expected(transaction, config) || transaction.environment !== data.environment) {
    return json({ error: "invalid_signature" }, 400);
  }
  if (transaction.productId !== PRODUCT_ID || typeof transaction.originalTransactionId !== "string" ||
      !transaction.originalTransactionId) {
    return json({ ok: true, handled: false }, 200);
  }

  try {
    const accounts = await deps.revoke(transaction.originalTransactionId);
    // Ids only, never a name or token.
    console.log("app-store-notifications revoked", type, notification.notificationUUID, accounts);
  } catch (error) {
    console.error("app-store-notifications revoke failed", error instanceof Error ? error.message : String(error));
    return json({ error: "revoke_failed" }, 500);
  }
  return json({ ok: true, handled: true }, 200);
}
