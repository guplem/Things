# Mandatory red-green TDD for pure-Dart logic

## Context

Merging to `main` deploys to production immediately, and PRs are agent-written, so a regression that reaches `main` reaches users. The repo grew good tests for the prioritization algorithm, categorization, scheduling, the datetime helpers, and (later) the streamed-repository cache, but nothing in the docs required tests to be written *first*. Without that rule, an agent can add behaviour and only backfill a test that passes against whatever it wrote, which pins the implementation rather than the intended behaviour.

## Decision

New behaviour in pure-Dart logic is developed test-first, red-green-refactor: write a failing test that pins the intended behaviour (**red**), make it pass with the smallest change (**green**), then refactor with the test as the safety net. A bug fix starts with a failing test that reproduces the bug.

- **Scope:** all pure-Dart logic (models and their validation, repositories' non-Firestore logic, the prioritization algorithm, categorization, scheduling). Widget/UI code is kept thin so the logic worth testing lives in pure Dart; widget tests are welcome where they pay off but are not the default.
- **Setup:** tests stay pure Dart (no Firestore emulator), modeled after `things/test/algorithm_test.dart` / `categorization_test.dart`, with `LoggedUserService();` at the start of `main()` so the singletons resolve. Tests of `packages/things_core/` use `package:test`, need no `LoggedUserService()`, and run with `dart test`. The one exception is the tests of `things/firestore.rules` in `things/firestore_rules_test/`: they run in the Firestore emulator (`npm test`), because only the emulator evaluates the rules. See `adr/0002-firestore-security-rules-authorization.md`.
- **Enforcement:** the `analyze-and-test` check required by the "Requirements for merge" ruleset runs `flutter test`, the core package's `dart test`, and the rules tests on every PR; red tests cannot merge.

**Rejected alternatives:** a coverage-threshold gate (measures quantity, not behaviour, and punishes the intentionally thin, honestly-untested UI layer; rejected for adding friction without adding safety); mandatory widget tests for every screen (high maintenance cost for this app's thin UI; rejected in favour of logic-first testing).

## Consequences

**Positive:** regressions are pinned before the fix exists; every agent PR carries its own proof of the behaviour it changed; the suite grows exactly where behaviour changes.

**Trade-offs and follow-up:** the "test written first" step is a process rule enforceable only by review discipline, because CI sees only the final state (a passing test and its code), not the order they were written in. The reviewer, not CI, confirms the test would have failed before the change.
