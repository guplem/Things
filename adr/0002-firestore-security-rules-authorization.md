# Firestore security rules as the authorization layer

## Context

Firestore had no versioned security rules. Firebase defaults to denying all client access once any rules are published, but until this change nothing in the repo defined rules at all, so access was effectively whatever was last set by hand in the Firebase console (untracked, unreviewed, and easy to drift from what the app's client code assumes).

The only access control that existed was client-side: `AccessGuard` (`things/lib/router/guard/access_guard.dart`) calls `GroupFS.loggedUserHasAccessTo` (`things/lib/module/group/data/group_fs.dart`) to decide whether to allow navigation into a group's routes. A client-side check is not a security boundary: any signed-in user can bypass the Flutter app and call the Firestore SDK or REST API directly, so route guards alone cannot enforce group membership.

## Decision

`things/firestore.rules` is the authoritative, versioned authorization layer for Firestore, enforced server-side. It is deployed by CI alongside hosting, so it always matches what is in the repo:

- `.github/workflows/automatic-deployment.yml` deploys with `deploy --only hosting,firestore --project ${{ vars.FIREBASE_PROJECT_ID }}` on every push to `main`. The `firestore` target deploys both rules and indexes together; see `adr/0004-fork-portable-deployment-pipeline.md` for why the project comes from a repo variable instead of a hardcoded default.
- `things/firebase.json` points at the rules via its `firestore.rules` key; a `firestore.indexes` key points at `things/firestore.indexes.json`, today an empty skeleton (no composite indexes defined) that holds no authorization logic.

The rules encode:

- **`users/{userId}`**: readable by any signed-in user (needed for user search and showing member avatars); writable only by the document's owner (`request.auth.uid == userId`).
- **`groups/{groupId}`**: readable and writable only by members (`request.auth.uid in resource.data.members`); creation requires the creator to include themselves in `members`.
- **`groups/{groupId}/things/{thingId}`**: inherits the parent group's membership by calling `get()` on the group document and checking `members`, rather than duplicating a membership list on each Thing.
- **Everything else is denied by default.**

`AccessGuard` / `loggedUserHasAccessTo` remain as a UX layer only (redirecting unauthorized users before they hit a permission error). They are not a security boundary; `firestore.rules` is. `loggedUserHasAccessTo`'s fallback path was fixed in the same change to check `group.members` directly, since it previously granted access to any group that merely existed.

**Binding constraints for future work:**

- **Deny-by-default.** Any new top-level collection or subcollection needs an explicit rules block before it holds real data. Without one, it is unreachable (safe but broken) unless someone loosens the default, which must not be done to "unblock" a feature that needs its own scoped rule instead.
- **`users` read access is intentionally broad**, not an oversight: it lets any signed-in user look up other users. Narrow it only alongside a real invitation/discovery flow that limits *which* users are visible, not by removing read access outright.
- **The rules file is the single source of truth once deployed.** A push to `main` overwrites whatever is live in the Firebase console. Do not hand-edit rules in the console as a hotfix; they will be silently reverted on the next deploy.

## Consequences

**Positive:**

- Group and Thing data can no longer be read or written by a non-member, even via direct Firestore SDK/API calls that bypass the Flutter client entirely.
- The authorization policy is versioned, reviewable in pull requests, and reproducible from the repo instead of living only in the Firebase console.

**Trade-offs and follow-up:**

- Every new collection needs a corresponding rules block reviewed for correctness; forgetting one fails closed (blocks legitimate access) rather than open, which is safe but will surface as a bug report rather than a deploy-time error.
- `things/{thingId}`'s `get()` call on the parent group adds one extra document read to each rules evaluation; acceptable at current scale but worth revisiting if Thing read/write volume grows large enough for Firestore's per-`get()` rules pricing to matter.
