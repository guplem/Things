# Firestore security rules as the authorization layer

## Context

Firestore had no versioned security rules. Firebase defaults to denying all client access once any rules are published, but until this change nothing in the repo defined rules at all, so access was effectively whatever was last set by hand in the Firebase console (untracked, unreviewed, and easy to drift from what the app's client code assumes).

The only access control that existed was client-side: `AccessGuard` (`things/lib/router/guard/access_guard.dart`) calls `GroupFS.loggedUserHasAccessTo` (`things/lib/module/group/data/group_fs.dart`) to decide whether to allow navigation into a group's routes. A client-side check is not a security boundary: any signed-in user can bypass the Flutter app and call the Firestore SDK or REST API directly, so route guards alone cannot enforce group membership.

## Decision

`things/firestore.rules` is the authoritative, versioned authorization layer for Firestore, enforced server-side. It is deployed by CI alongside hosting, so it always matches what is in the repo:

- `.github/workflows/automatic-deployment.yml` deploys with `deploy --only hosting,firestore --project ${{ vars.FIREBASE_PROJECT_ID }}` on every push to `main`. The `firestore` target deploys both rules and indexes together; see `adr/0004-fork-portable-deployment-pipeline.md` for why the project comes from a repo variable instead of a hardcoded default.
- `things/firebase.json` points at the rules via its `firestore.rules` key; a `firestore.indexes` key points at `things/firestore.indexes.json`, it defines no composite indexes. It has one `fieldOverrides` entry that enables the collection group index on `inviters.email`, which the member picker query needs.

The rules encode:

- **`users/{userId}`**: private. Only the owner (`request.auth.uid == userId`) reads or writes it. It holds the email, the active Thing, group IDs, and session settings.
- **`publicProfiles/{userId}`**: the public part of a user, shown in group member lists. Any signed-in user can `get` one document, so co-members of a group see names even when they are not in each other's allow-lists. No one can `list` it. Only the owner writes it, and only the fields `displayName`, `photoURL`, and `colorSelected`. The rules check each value: `displayName` is null or a string of at most 200 characters, `photoURL` is null or an `https://` URL of at most 2048 characters (other members' apps load it, so a plain-http or `data:` URL could track who views the member list), and `colorSelected` is an integer. Other members' apps render these values, and `UserDirectory.userFromPublicProfile` falls back to a placeholder for a value that it cannot read.
- **`users/{userId}/inviters/{email}`**: the allow-list of the owner. Each person lists the emails of the people who may add that person to groups. The owner sets it in Settings. Only the owner reads and writes it, and only with a verified email. An entry holds two fields. `email` equals the document ID. `ownerEmail` equals the lowercased email of the writer's token. The member picker shows `ownerEmail` next to the name, because a display name is free text and alone could impersonate someone. Both emails must be printable ASCII and lowercase: on these characters the rules' `lower()` and Dart's `toLowerCase()` agree, so the app and the rules match by construction. `UserDirectory.normalizedEmail` refuses other emails.
- **Collection group rule `/{path=**}/inviters/{email}`**: allows `list` only when the token `email_verified` is true and `resource.data.email` equals the lowercased token email. The member picker runs `collectionGroup("inviters").where("email", ==, myEmail)`, takes the parent uids, and reads their `publicProfiles`. Anyone can sign up with an email address that they do not own, so an unverified email cannot identify a person. The picker shows an unverified user a button to send the verification email.
- **`groups/{groupId}`**: readable and writable only by members (`request.auth.uid in resource.data.members`); creation requires the creator to include themselves in `members`.
- **`groups/{groupId}/things/{thingId}`**: inherits the parent group's membership by calling `get()` on the group document and checking `members`, rather than duplicating a membership list on each Thing.
- **Everything else is denied by default.**

`AccessGuard` / `loggedUserHasAccessTo` remain as a UX layer only (redirecting unauthorized users before they hit a permission error). They are not a security boundary; `firestore.rules` is. `loggedUserHasAccessTo`'s fallback path was fixed in the same change to check `group.members` directly, since it previously granted access to any group that merely existed.

**Binding constraints for future work:**

- **Deny-by-default.** Any new top-level collection or subcollection needs an explicit rules block before it holds real data. Without one, it is unreachable (safe but broken) unless someone loosens the default, which must not be done to "unblock" a feature that needs its own scoped rule instead.
- **No `list` on any user-facing collection, with one guarded exception.** A person learns a uid only from a shared group or from the allow-list query. The exception is the `list` on the collection group `inviters`, which requires a verified email and an `email ==` filter equal to the asker's own email. Do not add `list` to `users` or `publicProfiles`. Do not weaken the guard of the `inviters` rule.
- **Other users' data only through the public copies.** Code reads another user through `publicProfiles` (`UserDirectory` in `packages/things_core/lib/src/user/user_directory.dart`). Never make `users/{uid}` readable by other users. Put a new field that others must see in `publicProfiles` and in the rules key list.
- **The public profile is published by the owner.** `UserRepository.publishPublicData` writes `publicProfiles/{uid}` on every change of the logged user, so it heals itself. A member who has not opened the app since this change has no public profile. That member shows as a placeholder until the member opens the app.
- **Keep the rules tests green, and add tests with each rules change.** `things/firestore_rules_test/` runs `firestore.rules` in the Firestore emulator (`npm test` starts it). The required `analyze-and-test` job in `.github/workflows/pull-request-checks.yml` runs it.
- **The rules file is the single source of truth once deployed.** A push to `main` overwrites whatever is live in the Firebase console. Do not hand-edit rules in the console as a hotfix; they will be silently reverted on the next deploy.

## Consequences

**Positive:**

- Group and Thing data can no longer be read or written by a non-member, even via direct Firestore SDK/API calls that bypass the Flutter client entirely.
- The authorization policy is versioned, reviewable in pull requests, and reproducible from the repo instead of living only in the Firebase console.

**Trade-offs and follow-up:**

- A stranger who is signed in can learn nothing by email. A person can learn only which users allow-listed their verified email, and the public profile of a uid that the person already knows.
- Until #67, the allow-list filters only the member picker. A group member can still write any uid into `members`. Follow-up (#67): group writes will add only members who allow-listed the writer, checked with `exists(/users/<new member>/inviters/<writer email>)`.
- Every new collection needs a corresponding rules block reviewed for correctness; forgetting one fails closed (blocks legitimate access) rather than open, which is safe but will surface as a bug report rather than a deploy-time error.
- `things/{thingId}`'s `get()` call on the parent group adds one extra document read to each rules evaluation; acceptable at current scale but worth revisiting if Thing read/write volume grows large enough for Firestore's per-`get()` rules pricing to matter.
