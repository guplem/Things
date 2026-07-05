---
name: rename-symbol
description: Safely rename or refactor a symbol by searching every naming-case variant in code, tests, docs, configs, and JSON. Use when renaming any identifier so no reference is missed.
---

# Rename a symbol safely

When renaming or refactoring any symbol, search **all** naming variants (camelCase, PascalCase, snake_case, kebab-case, UPPER_CASE) across the entire project (including tests, docs, configs, `.arb` translation files, and JSON), not just the obvious code references. A missed variant in a config key, a translation key, or a JSON file is the usual cause of a rename that compiles but breaks at runtime.

Two extra traps in this repo:

- **Generated files** (`*.mapper.dart`, `*.gr.dart`, `lib/l10n/app_localizations*.dart`) also contain the old name. Never edit them; re-run codegen after renaming the source and confirm no stale references remain.
- **`@MappableField(key: "...")` keys are Firestore field names.** Renaming a Dart field is safe; changing the `key:` string changes the stored document schema and breaks existing data. Leave the `key:` untouched unless the user explicitly asks for a data migration.
