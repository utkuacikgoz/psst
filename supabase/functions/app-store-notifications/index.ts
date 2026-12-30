import { createClient } from "jsr:@supabase/supabase-js@2";
import { verifyAppleJws } from "../_shared/apple_jws.ts";
import { parseRoots } from "../verify-plus/roots.ts";
import { handleNotification, type NotificationConfig } from "./handler.ts";

// Apple calls this (App Store Server Notifications V2): no user token, so
// verify_jwt is off; Apple's signature is the check. Same settings as verify-plus.
const service = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
  auth: { persistSession: false },
});

function config(): NotificationConfig | null {
  const env = Deno.env.get("APP_STORE_ENVIRONMENT");
  const bundleId = Deno.env.get("APP_STORE_BUNDLE_ID");
  if ((env !== "Production" && env !== "Sandbox") || !bundleId) return null;
  const appId = Number(Deno.env.get("APP_STORE_APP_ID"));
  return {
    bundleId,
    environments: env === "Production" ? ["Production", "Sandbox"] : ["Sandbox"],
    appAppleId: Number.isFinite(appId) && appId > 0 ? appId : undefined,
  };
}

Deno.serve((req) => handleNotification(req, {
  config: config(),
  verifyJws: (jws) => verifyAppleJws(jws, parseRoots(Deno.env.get("APPLE_ROOT_CA_BASE64") ?? "")),
  async revoke(originalTransactionId) {
    const { data, error } = await service.rpc("revoke_verified_plus", { p_original_id: originalTransactionId });
    if (error) throw new Error(`${error.code ?? ""} ${error.message}`);
    return typeof data === "number" ? data : 0;
  },
}));
