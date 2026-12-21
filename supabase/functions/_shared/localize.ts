/**
 * Notifications in the reader's language (owner pick 8A, 1.0.11 round; texts on the
 * "Psst Notifications" page). The server never learns anyone's language: it sends an
 * English key with its values, and iOS looks the key up in the app's string catalog.
 * Only builds that carry the keys get them (1.0.12 is build 52 and later); older
 * apps get the plain English text as before.
 */
export const LOCALIZED_PUSH_BUILD = 52;

/** An English text key ("Quiet week. Psst %@?") and the values for its placeholders. */
export interface LocText {
  key: string;
  args?: string[];
}

export interface Loc {
  title?: LocText | null;
  body?: LocText | null;
}

export function localizes(appBuild: number | null | undefined): boolean {
  return (appBuild ?? 0) >= LOCALIZED_PUSH_BUILD;
}

/**
 * The alert with iOS's localization keys added when the reader's app has them.
 * title and body stay as the English fallback.
 */
export function localizedAlert<T extends { title?: string; body: string }>(
  alert: T,
  loc: Loc | null | undefined,
  appBuild: number | null | undefined,
): T & Record<string, unknown> {
  const out: Record<string, unknown> = { ...alert };
  if (loc && localizes(appBuild)) {
    if (loc.title) {
      out["title-loc-key"] = loc.title.key;
      out["title-loc-args"] = (loc.title.args ?? []).map(String);
    }
    if (loc.body) {
      out["loc-key"] = loc.body.key;
      out["loc-args"] = (loc.body.args ?? []).map(String);
    }
  }
  return out as T & Record<string, unknown>;
}
