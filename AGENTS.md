# Things

Flutter web app that manages tasks ("Things") and automatically picks the next one to work on. Backed by Firebase (Firestore + Auth + Hosting). The app code lives in `things/`. The models and the pure decision logic live in the Dart package `packages/things_core/` (docs: `packages/things_core/README.md`). The `things` command-line program lives in the Dart package `packages/things_cli/` (docs: `packages/things_cli/README.md`). Its agent skill, `packages/things_cli/agent_skill/things/SKILL.md`, is for AI assistants of people who use Things, not for agents that develop this repository. Architecture, patterns, and setup: `things/README.md`; read its "Project Guidelines" section before writing code.

Delegate to these agents at the right moments (each agent's own description covers what it does):

- **pattern-scout**: before implementing any non-trivial feature, widget, model, or repository, and any time you ask "how do we do X here?". Returns real code examples with distilled rules.
- **adr-checker**: **consult mode** before implementing in any ADR-relevant area (the "Architecture Decision Records (ADRs)" section lists them); **maintain mode** after such changes to create or update ADRs.
- **validate**: before creating a PR or pushing, and any time you need to confirm the code still passes. Runs the repo's checks in CI's order (codegen, localizations, format, analyze, tests) and reports pass or fail.
- **docs-checker**: after a change that could affect documented content (features, commands, structure, patterns, counts). Checks every doc home against the code and fixes drift; it does not author ADRs.

Beyond them, spawn subagents liberally: offload research, code exploration, and parallel analysis so the files they read stay out of your main context. Give each subagent one task.

## Writing style

The people who read your output may read English as a second language and may be new to the area. Two layers apply. This section is the one home for both: no other file restates them.

**Layer 1 covers every piece of prose you write**: chat replies, PR and issue text, review comments, commit messages, and every document below. It follows Zinsser's four principles, which are simplicity, brevity, clarity, and humanity.

- **Short sentences, one idea each.** Use common words. Avoid idioms, slang, and cultural references.
- **Lead with the answer**, then only the detail that changes what the reader does. Cut filler and hedging. Do not use em dashes.
- **Assume a short attention span.** The reader usually skims to make a quick decision (which PR to review, which issue to pick), with little context and little time; put the single most important thing first, and make each part land even if they stop after the first line.
- **Gloss each jargon term, acronym, or tool/library name on first use** in one short clause, or pick a simpler word.
- **Explain a concept briefly before going deeper.** Do not assume a flow, tool, or pattern is already known.
- **Assume junior-level knowledge of the area.** Name the things you reference (files, commands, terms) instead of assuming the reader can guess.

**Layer 2 adds ASD-STE100 on top, for technical documents only**: `AGENTS.md` and area docs, ADRs, `things/README.md`, skills, subagents, and code comments. ASD-STE100 (Simplified Technical English) is a controlled-English standard from the aerospace industry. A maintenance manual must carry one reading and one only, and these documents have the same job.

- **Active voice only.** Name the actor: "the hook formats the file", not "the file gets formatted".
- **One meaning per word, and the same word for the same thing every time.** Never swap in a synonym for variety.
- **One instruction per sentence, and start the sentence with the verb.** Write "Run the migration", not "The migration should be run".
- **No `-ing` verb form as a noun or as a sentence opener.** Write "Use the skill to create a branch", not "Creating a branch is done with the skill".
- **About 20 words per sentence at most** (25 in descriptive text).
- **Leave out no word that guards the meaning.** Write "the file that you changed" when "the file you changed" could be misread.

Both layers cover prose only. Neither covers code identifiers or text you quote word for word.

## Commands (run from `things/`; the core package has its own, see `packages/things_core/README.md`)

| Purpose | Command |
|---|---|
| Install deps | `flutter pub get` |
| Codegen (after model or route changes) | `dart run build_runner build --delete-conflicting-outputs` |
| Localizations (after `.arb` changes) | `flutter gen-l10n` |
| Format check (excludes generated files) | see the **validate** agent |
| Analyze | `flutter analyze` |
| Tests | `flutter test` |
| Run locally (needs `instance.json`, see "Instance values" in `things/README.md`) | `flutter run -d chrome --dart-define-from-file=instance.json` |
| Firestore rules tests (from `things/firestore_rules_test/`; needs Node and Java) | `npm ci && npm test` |
| Checks of every package under `packages/` (run from the repository root) | `./packages/check.sh` |

Whenever you verify a change, delegate to the **validate** agent: it runs codegen, localizations, the format check, analyze, and tests in CI's order and reports pass or fail.

## Rules

- **Never hand-edit generated files**: `*.mapper.dart` (dart_mappable serialization), `*.gr.dart` (auto_route navigation), `lib/l10n/app_localizations*.dart`. Change the source and re-run codegen. Sources: the models in `packages/things_core/lib/src/` (codegen runs from `packages/things_core/`), `lib/router/app_router.dart`, and `lib/l10n/app_*.arb`. The core package also commits its own `*.mapper.dart` files.
- **Pushing to `main` deploys to production** (GitHub Actions -> Firebase Hosting, all sites). Never push to `main`.
- Lints beyond the Flutter defaults (`analysis_options.shared.yaml` at the root, included by the app and by each package): double quotes, package imports only, explicit return types and public-API types. Formatter line width is 150.
- New feature code follows the module layout in `things/README.md` ("Directory Structure"): `lib/module/<feature>/` with `data/` for the repository and the app-side model file, and `*_page` / `*_editor` / `*_selector` / `*_preview` widgets. The model itself and its pure logic live in `packages/things_core/lib/src/`; the app file re-exports it and adds the Flutter-only extension. Whenever you add a feature or module, use the `add-feature-module` skill.
- Repositories are singletons with an in-memory cache synced from Firestore streams (`lib/data/i_repository.dart`, `lib/data/i_streamed_repository.dart`). Use `Repository().get([id])` notifiers for UI; `rawData` only for instant calculations.
- Navigation uses auto_route with guards (`AuthGuard`, `AccessGuard`, `AdminGuard`, `DebugGuard`). Always `AppRouter().navigate(...)`, never `push()`: navigate keeps web URLs correct.
- UI conventions: `ThemeCustom.colorScheme(context)` / `ThemeCustom.textTheme(context)` instead of `Theme.of(context)`; every user-visible string through `localizedText(context).<key>`, never hardcoded; prefer `ValueNotifier` + `ValueListenableBuilder` over `setState`.
- Translations: add keys to BOTH `lib/l10n/app_en.arb` and `app_es.arb`, then run `flutter gen-l10n`.
- Tests of the app live in `things/test/`; tests of the models and pure logic live in `packages/things_core/test/`. Both are pure Dart (no Firestore emulator). The one exception is the tests of `things/firestore.rules` in `things/firestore_rules_test/` (Node, run with the emulator). Model new app tests after `algorithm_test.dart` / `categorization_test.dart`, and call `LoggedUserService();` at the start of `main()` so singletons resolve. Core tests use `package:test` (not `flutter_test`) and pass every input, so they need no singleton setup.
- `identical(...)` proves something only when identity **is** the contract (`streamed_repository_test.dart` pins that the cache hands out the same notifier, and a different one after a replacement). Never assert it as a proxy for "the expensive work was skipped": an implementation that redoes the work into the same object passes too. Assert the visible result, plus a counter marked `@visibleForTesting` when the result alone cannot tell the two apart.

## Gotchas

- Generated files are committed (`*.mapper.dart` in both the app and the core package, `*.gr.dart`, `lib/l10n/app_localizations*.dart`, `firebase_options.dart`), so a fresh clone compiles as-is. Re-run codegen and `flutter gen-l10n` only after you change their sources (the models in `packages/things_core/lib/src/`, `app_router.dart`, `app_*.arb`); the committed output is then updated in the same commit.
- CI pins the Flutter version in `things/.fvmrc`; change the pin only in a pull request (see `adr/0011-pinned-flutter-version-in-ci.md`).
- `things/pubspec.yaml` `version:` is overwritten at build time by CI from the GitHub Actions run number and is not committed back, so the value in git is only a placeholder; do not rely on it or bump it by hand.
- The `use_build_context_synchronously` lint is disabled: you must still check `context.mounted` after every `await` before using a `BuildContext`.
- `packages/things_cli/` reads a few stored Firestore field names by hand (for example `members` of a group), and its Thing commands call `things_core` with the same inputs as the app. When you change a `@MappableField(key:)`, or the inputs or writes of an app call into the core (`Prioritization`, `ThingMutations`, `UserMutations`), update the CLI in the same change.
- `users/{uid}` is readable only by its owner. Other people see a user only through `publicProfiles/{uid}`, and find a user to add to a group only through that user's allow-list `users/{uid}/inviters/{email}` (`UserDirectory` in the core package). When you add a user field that others must see, add it to `UserDirectory` and to `firestore.rules`, and run the rules tests.
- `things/firestore.rules` checks the type and size of each key that a write adds or changes in a group, a Thing or a user document, and refuses keys outside its list (`isValidGroup`, `isValidThing`, `isValidUser`). When you add or rename a stored key (`@MappableField(key:)`), add it to that list in the same change; `packages/things_core/test/firestore_rules_keys_test.dart` fails otherwise. A group write may add at most `GroupMembership.maxAddedPerWrite` people, each of whom allow-listed the writer. Never write a whole group document after its creation: send only the changed fields and change `members` with `arrayUnion`/`arrayRemove` (`GroupRepository.saveChanges`), or a stale copy re-adds a removed person and the rules refuse the write.
- A stored date decodes as a UTC `DateTime`, and the core reads the day and the hour of each date as they are. In the app, read a stored Thing only with `thingFromFirestore` (`things/lib/module/thing/data/thing_fs.dart`): it moves every date into the zone of the device, like the app's `DateTime.now()`. Never call `thingFromStored` or `ThingFSMapper.fromMap` on a stored document in the app. When you add a date field to `ThingFS`, add it to `ThingFS.withDates` and to `thingInZone` of the CLI; a test in each package fails otherwise.
- `lib/sandbox/` is a debug-only playground (blocked in release by `DebugGuard`).
- `Dependency.dependantThingId` exists only to keep dependencies unique as Map keys (several Things can depend on the same Thing); do not remove it as "unused".
- Instance-specific values (Firebase project id, admin UIDs, Google OAuth client id, credits, external links) come from `--dart-define` and are read only in `things/lib/global/app_config.dart`; never commit an instance's value (the credits are the one exception: they default to the project's author). The list is "Instance values" in `things/README.md`. `things/lib/global/firebase_options.dart` is generated by `flutterfire configure`, and `main.dart` refuses to start when its `projectId` differs from `FIREBASE_PROJECT_ID`. CI deploys need the repo secret `FIREBASE_SERVICE_ACCOUNT` and variable `FIREBASE_PROJECT_ID` (optional `FIREBASE_HOSTING_SITES`).

## Test-Driven Development (mandatory)

New behaviour is developed **test-first, red-green-refactor**. Before changing logic, write a failing test in `things/test/` that pins the behaviour you want (**red**), make it pass with the smallest change (**green**), then clean up (**refactor**) with the test as your safety net. Bug fixes start with a test that reproduces the bug.

- This applies to all pure-Dart logic: models and their validation, repositories' non-Firestore logic, the prioritization algorithm, categorization, and scheduling. Test setup rules (pure Dart, `LoggedUserService();`) are in the Rules section above.
- Widget/UI code is kept thin: push anything worth testing into pure Dart. Widget tests are welcome where they pay off but are not the default.
- The gate: CI runs `flutter test` on every PR (`.github/workflows/pull-request-checks.yml`) and the "Requirements for merge" ruleset blocks merging until the `analyze-and-test` check is green. Full rationale: `adr/0007-red-green-tdd.md`.

## Git Workflow

- Branch from `main`, PR back to `main` (merging deploys to production). Whenever you create a branch, use the `create-branch` skill.
- Conventional commits: `feat:`, `fix:`, `refactor:`, `chore:`, `docs:`, `test:`.
- Local git hooks run the format check and `flutter analyze` before each commit (`lefthook.yml`; setup in `things/README.md`). CI is the real gate; if an older local Flutter fails analyze spuriously, `git commit --no-verify` bypasses the hook once.

### Staging, Committing & Pushing

> **HARD RULE - NO EXCEPTIONS**

You are **NEVER** allowed to stage, commit, or push changes unless the user **explicitly and directly instructs you to do so** in their message.

- Do **not** commit after completing a task "for convenience".
- Do **not** push after committing unless separately instructed.
- Do **not** interpret phrases like "make it work", "fix it", or "apply the changes" as permission to commit or push.
- A prior instruction to commit does **not** grant permission to commit again later; each commit/push requires its own explicit instruction.

If in doubt: make the code changes, stop, and wait. Whenever the user authorizes a commit, use the `write-commit` skill.

## GitHub Issues, PRs, and Other Artifacts

- **Always self-assign PRs** when creating them.
- **Always link PRs to issues** using `Closes #N` in the PR body so issues auto-close on merge.
- **Always add the `waiting-for-human-check` label** when creating GitHub issues, pull requests, or any other reviewable artifact. This signals that no human has verified the content yet. Once a human reviews it, the label is removed. The label communicates state (unreviewed), not origin.

If the repository does not have a `waiting-for-human-check` label, create it first:

```bash
gh label create "waiting-for-human-check" --description "No human has verified this yet -- direct AI output" --color "D93F0B"
```

Whenever you create a GitHub issue, use the `create-issue` skill. Whenever you implement one, use the `implement-issue` skill. Whenever you review a pull request, use the `review-pr` skill.

## Documentation Organization

Each kind of knowledge has one home. Write a change in the home that matches it; never duplicate the same content across homes. What decides the home is **when the file loads** and **how deep it goes**, not its subject.

| Home | Loaded | Holds |
|------|--------|-------|
| `AGENTS.md` | Every session | The map: architecture facts, conventions, gotchas, and the ADR index. Points to the homes below; does not repeat their depth. (`CLAUDE.md` is a one-line `@AGENTS.md` shim.) |
| `.claude/skills/<name>/SKILL.md` | On demand, when the task matches | One procedure: how to do X. |
| `adr/NNNN-*.md` | On demand, via adr-checker | One architectural decision and its why. |
| `packages/things_cli/agent_skill/things/SKILL.md` | By the AI assistant of a person who uses Things (written by `things agent-skill`) | How to use the `things` program. After an edit, run `dart run tool/embed_agent_skill.dart` in `packages/things_cli/`. |
| `things/README.md` | Read by humans, but also useful to agents | What the app is, setup, run, test, deploy, and the "Project Guidelines". |
| `SECURITY.md` | Read by a person who finds a vulnerability | How to report it in private, what to include, and when to expect an answer. |
| `CONTRIBUTING.md` | Read by a new contributor | The path through setup, checks, review, and merge, as links to the homes above. |

**Rules:**

- ADRs are agent-only: never reference or list them in a `README.md`.
- Number ADRs sequentially (`NNNN-kebab-title.md`) and never renumber an existing file. Index each one as a one-line row in the table below, never a summary.
- Do not duplicate content between `things/README.md` and `AGENTS.md`; reference it instead.
- `CLAUDE.md` is a one-line `@AGENTS.md` shim; edit `AGENTS.md` instead.

## Architecture Decision Records (ADRs)

ADRs live in `adr/`. Each records one architectural decision or cross-cutting standard and why. **One ADR per pattern, kept alive**: when a pattern changes, update its ADR in place; create a new ADR only for a genuinely new pattern. Most changes need no ADR.

**Before implementing** in an area that may carry a decision, delegate to the **adr-checker** agent in consult mode. These areas usually carry decisions: the Firestore data model and repository/caching strategy, auth and route guards, navigation, state management, the prioritization algorithm's behavior contract, localization, theming, and deployment/CI.

**After implementing**, delegate to the **adr-checker** agent in maintain mode only if you introduced a new architectural pattern or changed one an ADR already records.

| ADR | Topic |
|-----|-------|
| `0001-agent-docs-structure.md` | `AGENTS.md` map + Claude-Code-only skills/subagents/settings; replaces `.github/copilot-instructions.md` |
| `0002-firestore-security-rules-authorization.md` | `things/firestore.rules` is the enforced authz layer, deploy-by-CI, deny-by-default for new collections |
| `0003-instance-specific-values-in-appconfig.md` | Instance values come from `--dart-define` into `AppConfig`, never from git; empty disables the feature |
| `0004-fork-portable-deployment-pipeline.md` | Fork-portable deploy: project/sites/service-account come from repo vars (`FIREBASE_PROJECT_ID`) & secrets, not files |
| `0005-ci-never-commits-back-to-main.md` | CI never commits/pushes to `main`; version derived from `github.run_number`, README TOC generator removed |
| `0006-billing-abuse-defenses-deferred-until-blaze.md` | Billing-abuse defenses (kill switch, App Check, key restriction) deferred until Blaze; Spark plan caps cost at $0 |
| `0007-red-green-tdd.md` | Mandatory red-green TDD for pure-Dart logic; the required `analyze-and-test` check is the gate |
| `0008-streamed-repository-cache.md` | Singleton repositories with an in-memory cache synced from Firestore streams; `get()` notifiers for UI |
| `0009-auto-route-navigation-with-guards.md` | auto_route navigation via `AppRouter().navigate`; per-route guards are UX, Firestore rules are the boundary |
| `0010-dart-mappable-firestore-models.md` | `*_fs.dart` dart_mappable models; `@MappableField(key:)` is the stored schema; mappers committed |
| `0011-pinned-flutter-version-in-ci.md` | CI installs the Flutter version pinned in `things/.fvmrc`, never the floating `stable` channel; bump by PR |
| `0012-pure-dart-core-package.md` | `packages/things_core` holds models + pure logic; explicit inputs, zone carried by the dates |
| `0013-pure-dart-cli-as-second-firestore-client.md` | `packages/things_cli/` is pure Dart, acts as the person via REST; `firestore.rules` stay the authz layer; zone only from `--tz` |
| `0014-cli-release-pipeline.md` | CLI binaries per platform as GitHub Releases (`cli-v<run-based version>`), checksummed; per-user install scripts; `things update` self-update |

## Coding Standards

- **Match existing patterns.** Before writing code, find similar implementations and follow their style, structure, and conventions (the **pattern-scout** agent does this).
- **Explicit type annotations** are mandatory for all parameters, return types, and non-trivial variables.
- **Comment the _why_, never the _what_.** A comment must carry information the code cannot: a non-obvious constraint, an intentional divergence, a gotcha a future reader would reintroduce. Do not document self-explanatory names or signatures, and match the comment density of the surrounding file.
- **Dialog `builder` uses its own `context`.** In a `showDialog` / `showModalBottomSheet` `builder`, name the parameter `context` and build the dialog from it (matches `session_schedule.dart`, `save_before_exit_warning.dart`); never read the enclosing method's context inside the builder. Name a callback argument you never use `_` (then `__`, `___`), like the trailing `child` of a `ValueListenableBuilder`.

## Refactoring Safety

Whenever you rename or refactor a symbol, use the `rename-symbol` skill.

## Debugging

Whenever a fix attempt fails or a bug needs root-causing, use the `debug` skill.

## Writing Prompts for Agents and Rules

Whenever you author or edit an AI-facing file (`AGENTS.md`, skills under `.claude/skills/`, subagents under `.claude/agents/`, spawned-agent prompts), use the `write-ai-instructions` skill.

## Self-Updating Rules

Whenever you discover something **extremely hard to find, deeply non-obvious, and time-saving for future sessions**, hit a pattern that **diverges from what an AI would write by default**, the user says **"every time" / "always" / "never"**, or **feedback on your own work reveals a standard you should have followed** (a PR review comment, a user correction), persist it immediately (narrowest scope that fits) instead of applying it only this session. Persist it in these shared, committed files, never in personal memory or the global config, so the whole team gets the lesson. For where to write it, use the `write-ai-instructions` skill.
