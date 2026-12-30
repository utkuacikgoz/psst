// Apple's signed transactions, checked with WebCrypto. Apple's own Node library
// can't run here: Supabase Edge Functions run on Deno, whose node:crypto has no
// X509Certificate.verify() or .raw, and jsonwebtoken can't read EC key curves, so
// every verification failed with VERIFICATION_FAILURE (status=1). The chain and
// signature checks are in _shared/apple_jws.ts (also used for App Store Server
// Notifications); the bundle, environment and app checks are here.
import { importPKCS8, SignJWT } from "npm:jose@5.10.0";
import { INTERMEDIATE_OID, LEAF_OID, verifyAppleJws } from "../_shared/apple_jws.ts";

export { INTERMEDIATE_OID, LEAF_OID };

export type AppleEnvironment = "Production" | "Sandbox";

export interface TransactionPayload {
  transactionId?: string;
  originalTransactionId?: string;
  productId?: string;
  bundleId?: string;
  environment?: string;
  appAppleId?: number;
  appAccountToken?: string;
  revocationDate?: number;
}

export interface Expectation {
  bundleId: string;
  environment: AppleEnvironment;
  /** Production transactions name the app; checked when given. */
  appAppleId?: number;
}

export async function verifySignedTransaction(
  jws: string, rootsBase64: string[], expect: Expectation, now = new Date(),
): Promise<TransactionPayload> {
  const transaction = await verifyAppleJws(jws, rootsBase64, now) as TransactionPayload;
  if (transaction.bundleId !== expect.bundleId) throw new Error("Wrong bundle");
  if (transaction.environment !== expect.environment) throw new Error("Wrong environment");
  if (expect.appAppleId !== undefined && transaction.appAppleId !== undefined &&
      transaction.appAppleId !== expect.appAppleId) {
    throw new Error("Wrong app");
  }
  return transaction;
}

export interface Credentials {
  privateKey: string;
  keyId: string;
  issuerId: string;
  bundleId: string;
}

const HOSTS: Record<AppleEnvironment, string> = {
  Production: "https://api.storekit.itunes.apple.com",
  Sandbox: "https://api.storekit-sandbox.itunes.apple.com",
};

/** Apple's current signed record of a transaction (App Store Server API, Get Transaction Info). */
export async function fetchSignedTransaction(
  transactionId: string, environment: AppleEnvironment, credentials: Credentials, fetchImpl: typeof fetch = fetch,
): Promise<string> {
  const key = await importPKCS8(credentials.privateKey.replace(/\\n/g, "\n"), "ES256");
  const token = await new SignJWT({ bid: credentials.bundleId })
    .setProtectedHeader({ alg: "ES256", kid: credentials.keyId, typ: "JWT" })
    .setIssuer(credentials.issuerId)
    .setIssuedAt()
    .setExpirationTime("5m")
    .setAudience("appstoreconnect-v1")
    .sign(key);
  const response = await fetchImpl(`${HOSTS[environment]}/inApps/v1/transactions/${encodeURIComponent(transactionId)}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!response.ok) {
    const body = (await response.text()).slice(0, 200);
    throw new Error(`Apple http=${response.status} ${body}`);
  }
  const signed = (await response.json())?.signedTransactionInfo;
  if (typeof signed !== "string") throw new Error("Apple sent no signedTransactionInfo");
  return signed;
}
