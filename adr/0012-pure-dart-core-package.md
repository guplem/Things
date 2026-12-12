# Pure-Dart core package for models and decision logic

## Context

The models and the decision logic (blocked, ready to do, next execution date) lived inside the Flutter app. They read the clock and the repository singletons, and they returned localized strings. Because of this, no tool outside the Flutter app could reuse them, and tests needed the singletons. Issue #44 needs the same logic in command-line tools.

## Decision

`packages/things_core/` is a pure-Dart package. It has no Flutter, Firebase, or localization dependency. It holds the dart_mappable models and their committed mappers, and the pure decision methods on `ThingFS`.

- **Explicit inputs.** A core function takes the time (`date`) and the other Things (`allThings`) as required arguments. It never calls `DateTime.now()` and never reads a singleton. `ThingFS.blockReason` returns the `ThingBlockReason` enum, not a localized string.
- **The zone travels in the dates.** The core has no time zone dependency and never picks a zone. It reads the day, hour, and weekday from the dates that the client passes, and it builds each new date in the zone of its input with `atSameZone` and `copyWithSameZone` (`lib/src/util/date_time_extensions.dart`). For a plain `DateTime`, these give exactly what the `DateTime` constructor and `copyWith` give. The app passes local `DateTime` values: a stored date decodes as a UTC date, so the app reads every stored Thing through `thingFromFirestore`, which moves each date into the zone of the device with `ThingFS.withDates` (issue #102). The CLI passes `TZDateTime` values (ADR 0013). `thingFromStored` takes an optional `parseDate` for old stored dates without an offset. In core code, never call `DateTime(...)` or `DateTime.copyWith` on an input date. Use the two helpers. Step calendar days with `atSameZone(year, month, day + n, ...)`, never with `add(Duration(days: n))`: a day of a daylight-saving change has 23 or 25 hours.
- **App side.** The app keeps its old import paths. Files such as `things/lib/module/thing/data/thing_fs.dart` re-export the core model and add app-only extensions (`ThingFSApp`, `GroupFSApp`, `UserFSApp`, `FrequencyDataApp`) for `BuildContext`, localized text, and IO. App callers pass `DateTime.now()` and `ThingRepository().rawData` themselves.
- **Stored schema is unchanged.** The golden test `packages/things_core/test/stored_schema_test.dart` compares the models with `test/fixtures/stored_documents.json`. Update the fixture only with an explicit data migration.
- **Warnings.** Core code reports warnings through `CoreLog.onWarning`. The `LoggedUserService` constructor routes it to `Debug.logWarning`, because that singleton is created first in the app and in the tests.
- **CI.** The package checks (pub get, codegen, format, `dart analyze --fatal-infos`, `dart test`) run inside the existing `analyze-and-test` job. The required check stays one check.
- **Prioritization.** `Prioritization` (`getBest`, `getThingsToDo`, `getSchedule`, `getSorted`, `nextAvailabilityDate`) takes the user settings and each Group's valid Need ids as arguments. `pickActiveThing` is the one decision for the active Thing: it takes the user document and passes every setting, the unmet Needs included, to `getBest`, so the pick and the session schedule leave out the same Things (issue #73). The app class `PrioritizationAlgorithm` keeps its signatures and only fills the missing arguments from the logged user and the repositories.
- **Mutations.** `ThingMutations` and `UserMutations` compute what each change writes (create, complete, remove a completion, reject, soft delete or restore, the automatic deletion stage, and the dependants to rewrite on a permanent delete). A partial update comes back as the stored fields in plain JSON. The repositories keep the Firestore write.

**Rejected alternatives:**
- A zone argument on every core function, or a `timezone` dependency in the core: rejected because it changes every signature and adds a dependency to the app. The zone in the dates needs neither. The core uses `timezone` only as a dev dependency, in tests.
- App models that extend the core models: rejected because the `FirestoreDocument` subclass chain and the `copyWith` return types would split into two hierarchies.
- Separate DTO classes (data transfer objects) for the tools: rejected because they create a second schema that can drift from the stored one.

## Consequences

**Positive:** the app and the tools run the same logic. Core tests are fast and need no setup.

**Trade-offs and follow-up:** a model change needs codegen in `packages/things_core`, and the app needs the matching extension. A new core function must take all its inputs as arguments. The app code must supply the defaults.
