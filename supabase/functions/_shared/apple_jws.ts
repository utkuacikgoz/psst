// Apple's signed data (JWS with an x5c chain), checked with WebCrypto. Used for
// transactions (verify-plus) and App Store Server Notifications
// (app-store-notifications). Same checks as Apple's library: the x5c chain up to
// one of Apple's roots, Apple's marker extensions on the leaf and intermediate,
// validity dates, then the ES256 signature. Returns the payload, unchecked:
// each caller checks the bundle and environment where its payload keeps them.
import * as x509 from "npm:@peculiar/x509@1.14.3";
import { compactVerify, decodeProtectedHeader } from "npm:jose@5.10.0";

/** Apple's marker on the App Store receipt-signing leaf certificate. */
export const LEAF_OID = "1.2.840.113635.100.6.11.1";
/** Apple's marker on the Worldwide Developer Relations intermediate. */
export const INTERMEDIATE_OID = "1.2.840.113635.100.6.2.1";

function certificate(base64: string): x509.X509Certificate {
  const bytes = Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));
  return new x509.X509Certificate(bytes);
}

function current(cert: x509.X509Certificate, at: Date): boolean {
  return cert.notBefore <= at && at <= cert.notAfter;
}

export async function verifyAppleJws(jws: string, rootsBase64: string[], now = new Date()): Promise<unknown> {
  if (!rootsBase64.length) throw new Error("Missing trust roots");
  const chain = decodeProtectedHeader(jws).x5c;
  if (!Array.isArray(chain) || chain.length !== 3) throw new Error("Invalid chain length");
  const leaf = certificate(chain[0]);
  const intermediate = certificate(chain[1]);

  let trusted: x509.X509Certificate | undefined;
  for (const root of rootsBase64.map(certificate)) {
    if (intermediate.issuer === root.subject &&
        await intermediate.verify({ publicKey: root.publicKey, signatureOnly: true })) {
      trusted = root;
      break;
    }
  }
  if (!trusted) throw new Error("Untrusted chain");
  if (leaf.issuer !== intermediate.subject ||
      !await leaf.verify({ publicKey: intermediate.publicKey, signatureOnly: true })) {
    throw new Error("Leaf not signed by intermediate");
  }
  if (!intermediate.getExtension(x509.BasicConstraintsExtension)?.ca) throw new Error("Intermediate is not a CA");
  if (!leaf.getExtension(LEAF_OID) || !intermediate.getExtension(INTERMEDIATE_OID)) {
    throw new Error("Not Apple's App Store certificates");
  }
  if (![leaf, intermediate, trusted].every((cert) => current(cert, now))) throw new Error("Certificate expired");

  const key = await leaf.publicKey.export({ name: "ECDSA", namedCurve: "P-256" }, ["verify"]);
  const { payload } = await compactVerify(jws, key, { algorithms: ["ES256"] });
  return JSON.parse(new TextDecoder().decode(payload));
}
