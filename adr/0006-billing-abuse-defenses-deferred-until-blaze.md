# Billing-abuse defenses deferred until the Blaze plan

## Context

The project runs on Firebase's free "Spark" plan, which has no billing account attached. Two protections already exist, but for a different purpose than cost: `things/firestore.rules` bounds *who* can read or write each document (`adr/0002-firestore-security-rules-authorization.md`), and Spark's fixed free quota bounds *how much* any client can consume before Firebase itself throttles or rejects requests. Auth accepts only Email and, when `AppConfig.googleOAuthClientId` is set, Google sign-in (`things/lib/main.dart`); there is no phone/SMS provider, so SMS "toll fraud" (tricking an app into sending paid verification texts) does not apply here.

Three defenses common on production Firebase apps do not exist in this repo: a billing kill-switch (a Cloud Function that disables billing once a budget threshold fires), Firebase App Check (rejects requests that don't come from the app's own verified client), and HTTP-referrer restriction on the web API key. This is a deliberate deferral, not an oversight, for two reasons:

- **Spark has no billing, so there is no money to protect.** The worst case today is quota exhaustion (slower responses or `429` errors for everyone), never a bill.
- **A Google Cloud Billing budget only alerts; it never stops spend.** It cannot pause a project or block usage once a threshold fires. The only way to actually cap spend automatically is the kill-switch pattern (budget alert -> Pub/Sub -> a Cloud Function that disables billing). So the safety of deferring these defenses holds only as long as the project stays on Spark, and stops holding the moment a billing account (the Blaze plan) is attached.

Separately, the web API key (`things/lib/global/firebase_options.dart`) is not a secret: Flutter web compiles it into the served JS bundle. Restricting it by HTTP referrer is a weak speed bump on any plan: `Origin`/`Referer` headers are set by the caller and easy to forge outside a browser, and a bot that signs up through the real app gets a real Firebase Auth token indistinguishable from a legitimate user's, regardless of which domain the request claims to come from.

## Decision

While this project, or a fork of it, has no Firebase billing account attached, its abuse-and-cost boundary is exactly:

1. **`things/firestore.rules`** bounds what any single authenticated account can reach.
2. **Spark's fixed free quota** bounds total consumption across all accounts; exceeding it degrades or blocks the app but never bills anyone.

A billing kill-switch, Firebase App Check, and web-API-key referrer restriction are intentionally not implemented. GitHub issue #25 tracks them as deferred work, not forgotten work.

**Trigger to revisit:** attaching a billing account (upgrading to Blaze), for this project or any fork of it. At that point:

- A billing kill-switch becomes **required** before go-live: Blaze has real, uncapped spend, and a Cloud Billing budget alone cannot stop it.
- Firebase App Check becomes **strongly recommended**: bot traffic then costs money per request instead of only consuming free quota.
- Web-API-key referrer restriction stays **low-value**, for the forgeability reason above; App Check, not key restriction, is the right answer to "is this really my app calling me."

**Rejected alternative:** implement App Check and web-API-key referrer restriction now, ahead of any billing account. Rejected because App Check would defend spend that cannot happen on Spark, and referrer restriction is weak on any plan (see Context); neither is worth its integration cost today, and both stay cheap to add later, at the Blaze trigger.

## Consequences

**Positive:**

- No effort spent building or maintaining billing-defense infrastructure while there is no bill it could protect.
- One explicit, checkable trigger (attaching a billing account) instead of an open-ended "do this eventually" that is easy to never revisit.

**Trade-offs and follow-up:**

- Spark quota exhaustion is still possible: a script that signs up real accounts and hammers reads/writes can degrade or interrupt the app for everyone, even though it costs no one money. Accepted as an availability risk, not a cost risk.
- `users/{userId}` is readable by any signed-in user (`adr/0002-firestore-security-rules-authorization.md`), the cheapest large scripted read available today. It is bounded only by Spark's quota, not by rules, so it is the first thing to reconsider if quota abuse actually happens.
- Upgrading to Blaze without implementing the kill-switch first would expose real, uncapped spend. GitHub issue #25 tracks that implementation work; whoever performs the Blaze upgrade must close it first.
