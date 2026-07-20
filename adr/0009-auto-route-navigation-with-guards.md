# auto_route navigation with route guards

## Context

A Flutter web app needs URL-correct navigation (deep links, browser back/forward buttons) and per-route access control: signed-in state, group access, admin-only pages, and debug-only areas.

## Decision

Navigation uses `auto_route` with generated routes (`lib/router/app_router.dart`, generated `*.gr.dart`). All navigation goes through `AppRouter().navigate(...)`; `push()` is forbidden because `navigate` keeps the web URL correct. Access control lives in route guards attached per route: `AuthGuard`, `AccessGuard`, `AdminGuard`, and `DebugGuard` (which blocks the `lib/sandbox/` playground in release builds). Client-side guards are UX only (they redirect an unauthorized user before a permission error); the enforced authorization layer is Firestore security rules (`adr/0002-firestore-security-rules-authorization.md`).

**Rejected alternatives:** Navigator 1.0 push/pop (breaks web URLs and deep links; rejected); go_router (auto_route's typed code-generated routes and guard model fit this codebase's explicit-types convention better; rejected).

## Consequences

**Positive:** URLs stay shareable and correct; access rules are declared once per route.

**Trade-offs and follow-up:** a route change requires codegen (`dart run build_runner build --delete-conflicting-outputs`) before the app compiles; guard changes are ADR-relevant and must stay consistent with the Firestore rules layer, which is the real security boundary.
