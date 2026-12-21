import { assertEquals } from "jsr:@std/assert@1";
import { LOCALIZED_PUSH_BUILD, localizedAlert } from "../_shared/localize.ts";
import { buildPayload } from "../_shared/deliver.ts";
import { buildJoinedPayload } from "../accept-invite/handler.ts";
import {
  buildInviteReminderPayload,
  buildQuietWeekPayload,
  buildRecapPayload,
} from "../weekly-recap/handler.ts";

// 8A (1.0.12): keys only for apps that carry them; the English stays as the fallback.
Deno.test("older apps get plain English, 1.0.12 gets the keys too", () => {
  const loc = { body: { key: "Quiet week. Psst %@?", args: ["Kim"] } };
  assertEquals(localizedAlert({ body: "Quiet week. Psst Kim?" }, loc, 51), {
    body: "Quiet week. Psst Kim?",
  });
  assertEquals(localizedAlert({ body: "Quiet week. Psst Kim?" }, loc, null), {
    body: "Quiet week. Psst Kim?",
  });
  assertEquals(
    localizedAlert(
      { body: "Quiet week. Psst Kim?" },
      loc,
      LOCALIZED_PUSH_BUILD,
    ),
    {
      body: "Quiet week. Psst Kim?",
      "loc-key": "Quiet week. Psst %@?",
      "loc-args": ["Kim"],
    },
  );
});

Deno.test("the quiet week and recap carry the database's keys", () => {
  const quiet = buildQuietWeekPayload({
    user_id: "u",
    connection_id: "c",
    body: "Quiet week. Psst Kim?",
    tokens: [],
    app_build: 52,
    loc: { body: { key: "Quiet week. Psst %@?", args: ["Kim"] } },
  });
  assertEquals(quiet.aps.alert["loc-args"], ["Kim"]);
  const recap = buildRecapPayload({
    user_id: "u",
    title: "Your week: 6 Pssts",
    body: "Mia is your #1.",
    tokens: [],
    app_build: 60,
    loc: {
      title: { key: "Your week: %@ Pssts", args: ["6"] },
      body: { key: "%@ is your #1.", args: ["Mia"] },
    },
  });
  assertEquals(recap.aps.alert["title-loc-key"], "Your week: %@ Pssts");
  assertEquals(recap.aps.alert["title-loc-args"], ["6"]);
  assertEquals(recap.aps.alert["loc-key"], "%@ is your #1.");
  assertEquals(recap.aps.alert.title, "Your week: 6 Pssts");
});

Deno.test("the joined and link-reminder pushes have their own keys", () => {
  const joined = buildJoinedPayload({
    connection_id: "c",
    joiner_name: "Kim",
    held_doodle: true,
    tokens: [],
    app_build: 52,
  });
  assertEquals(joined.aps.alert["title-loc-key"], "%@ is in");
  assertEquals(
    joined.aps.alert["loc-key"],
    "%@ got your doodle and joined. Tap to psst them.",
  );
  assertEquals(joined.aps.alert["loc-args"], ["Kim"]);
  const first = buildJoinedPayload({
    connection_id: "c",
    joiner_name: "Kim",
    tokens: [],
    app_build: 52,
  });
  assertEquals(first.aps.alert["loc-args"], []);
  const old = buildJoinedPayload({
    connection_id: "c",
    joiner_name: "Kim",
    tokens: [],
    app_build: 51,
  });
  assertEquals(old.aps.alert["loc-key"], undefined);
  const reminder = buildInviteReminderPayload({
    user_id: "u",
    code: "X",
    tokens: [],
    app_build: 52,
  });
  assertEquals(
    reminder.aps.alert["title-loc-key"],
    "Your Psst is still waiting",
  );
  assertEquals(reminder.aps.alert["loc-key"], "Send it again?");
});

Deno.test("only the doodle line of a Psst is translated", () => {
  const base = {
    event_id: "e",
    connection_id: "c",
    push_status: "pending" as const,
    sender_name: "Mia",
    tokens: [],
    app_build: 52,
  };
  assertEquals(
    buildPayload({ ...base, effect_id: "doodle" }).aps.alert["loc-key"],
    "drew you something ✎",
  );
  assertEquals(
    buildPayload({ ...base, effect_id: "psst", word: "boop" }).aps.alert,
    { title: "Mia", body: "boop" },
  );
  assertEquals(buildPayload({ ...base, effect_id: "super_psst" }).aps.alert, {
    title: "Mia",
    body: "Super Psst",
  });
  assertEquals(
    buildPayload({ ...base, effect_id: "doodle", app_build: 51 }).aps.alert,
    { title: "Mia", body: "drew you something ✎" },
  );
});
