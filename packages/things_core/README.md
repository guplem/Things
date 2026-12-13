# things_core

Pure-Dart models and decision logic of Things. The Flutter app (`things/`) and command-line tools both use this package, so they read, rank, and change Things in exactly the same way.

"Pure Dart" means that the package has no Flutter, Firebase, routing, or localization dependency. It runs with the plain `dart` command.

## What it holds

- **Models** (`lib/src/`): `ThingFS`, `GroupFS` with `NeedDefinition`, `UserFS`, `Dependency`, `ThingRef`, `FrequencyData`, `TimePeriod`, `GroupAvoidanceType`, and the weekly schedule (`WeeklySchedule`, `WeekSchedule`, `DayTimeFrame`, `DayTime`). Each model has a generated dart_mappable mapper (`*.mapper.dart`).
- **Decision logic**: the methods on `ThingFS` that tell whether a Thing is blocked, ready, or finished, when it runs next, and how important and urgent it is. `ThingFS.invalidReason` tells why a Thing cannot be saved (`ThingInvalidReason`: no name or description, incompatible dependencies, circular dependencies), so every client applies the same rules.
- **Prioritization** (`Prioritization`): `pickActiveThing` picks the person's next active Thing from their user document (with their unmet Needs, like `getSchedule`), and `heldBackByUnmetNeeds` names the Things that only an unmet Need holds back; the app and the `things` CLI both use them. `getBest` picks the next Thing, `getThingsToDo` filters the Things that need work, `getSchedule` plans a session, and `getSorted` ranks every Thing. `nextAvailabilityDate` returns the earliest time at which a repeating Thing becomes available again. `validNeedIdsByGroup` builds the Need-id map that they take.

- **Mutations** (`ThingMutations`, `UserMutations`): what each change writes. `create` returns the new `ThingFS`. `complete`, `removeCompletion`, `reject`, `softDeleteSwitch`, `frequencyChange`, `scheduleChange`, `edit` and the `UserMutations` functions (`setActiveThing` and the session settings) return the stored fields of a partial update, ready to send as one document update. `edit` writes the four frequency fields and the finish date together when one of them changes, like `frequencyChange`. `UserMutations.rejectionChanges` returns what the rejection page also changes in the person's settings when a Thing changes before a rejection. `deletionStage` tells the automatic clean-up what to do, and `dependantsWithoutDependencyOn` returns the dependants to rewrite when a Thing is erased. Completing a Thing writes nothing to its dependants. When the completed, rejected or deleted Thing is the user's active Thing, the app also writes `setActiveThing(newThing: null, ...)`.
- **Group deletion** (`GroupDeletion.run`): deletes a group with its Things in a safe order. The client passes the reads and the writes. First the dependants in other groups lose their dependencies on the group (`dependantsOf`, `dependantFields`); the client reads each one again and writes it under a guard. Then the Things go in commits of at most `GroupDeletion.maxThingWritesPerCommit`, in rounds until the server lists none. Last, the user's references (`userChanges`, written with field-level operations) and the group document go together. The app and the `things` CLI both use it, and a run that stops halfway can run again to finish.
- **Public user data** (`UserDirectory`): the fields of the public profile `publicProfiles/{uid}` (name, photo, color), the fields of an allow-list entry `users/{uid}/inviters/{email}`, and the email normalization that `firestore.rules` expects. Other people cannot read `users/{uid}`, so they read the profile.

Every method takes its inputs as arguments, including the current time (`date`) and the full set of Things (`allThings`). No method reads a singleton or calls `DateTime.now()` for you.

A dependency names its Thing by group and id, and `ThingLookup` finds it in `allThings`. The methods that read dependencies (`blockReason`, `blocked`, `readyToDo`, `hasUnfinishedDependency`, `dependenciesThings`) build one lookup per call. When you check many Things, build one `ThingLookup(allThings)` and pass it as `lookup`, so the cost grows in step with the library, not with its square. `Prioritization.getBest`, `pickActiveThing`, `getThingsToDo` and `heldBackByUnmetNeeds` build at most one lookup per call, or use the `lookup` that you pass. A method that gets a lookup reads only the lookup, so build it from the same set that you pass as `allThings`, and build a new one after that set changes.

The time zone is an input too: it is the zone of the dates that you pass. The core reads the day, the hour and the weekday of each date (for weekly schedules, repetition periods and waits), and it builds each new date in the zone of the date that it comes from (`atSameZone`, `copyWithSameZone`). Pass every date in one zone:

- A plain local `DateTime` is in the device's zone. The app passes these. A stored date decodes as a UTC `DateTime`, so the app moves each one into the device's zone first, with `ThingFS.withDates` and `toLocal`. A plain UTC date would make the core read the UTC day next to a local "now".
- A `TZDateTime` (package `timezone`) is in its own zone. The `things` CLI passes these, in the person's zone, so a server in UTC reads a "09:00-17:00" window in that zone. A stored date decodes as a UTC `DateTime`, so the CLI moves each one into the zone first. `thingFromStored` takes a `parseDate` for an old date text without an offset.

## Use

```dart
import "package:things_core/things_core.dart";

final ThingFS thing = ThingFSMapper.fromMap(json);
final bool ready = thing.readyToDo(date: now, endAvailableTime: sessionEnd, allThings: allThings);
```

`ThingFSMapper.fromMap`, `GroupFSMapper.fromMap`, and `UserFSMapper.fromMap` work with no setup: each model registers the custom mappers it needs.

To see the warnings that the core reports, set `CoreLog.onWarning` once at startup. By default the warnings go to `dart:developer`.

## Stored JSON form

The models read and write plain JSON values: strings, numbers, booleans, lists, and maps. No Firestore type (`Timestamp`, document reference) appears. The app writes exactly this form to Firestore. A tool that reads the Firestore REST API must decode each typed REST value (`stringValue`, `integerValue`, `arrayValue`, ...) to the plain value first.

| Value | Stored form | Example |
|---|---|---|
| `DateTime` | UTC ISO-8601 string | `"2024-03-05T06:07:08.009Z"` |
| `Duration` | integer microseconds | `durationMax: 300000000` (5 minutes) |
| `DayTime` (schedule time) | `"HH:MM"` string | `"08:05"` |
| `TimePeriod` | integer | `minute` 0, `hour` 1, `day` 2, `week` 3, `month` 4, `year` 5, `total` -1, `anyTime` -2 |
| `FinishedStatus` | integer | `fullyFinished` 0, `temporallyFinished` 1 |
| `GroupAvoidanceType` | integer | `deprioritize` 0, `avoid` 1, `completelyAvoid` 2 |
| `Set` | list | `needs: ["n1"]` |
| Document type | `documentType` string | `"Thing"`, `"Group"`, `"User"` |

Two fields are not stored in the document, because Firestore keeps them in the path:

- `id` is the document id.
- `groupId` of a Thing is the id of its parent Group (`groups/{groupId}/things/{id}`).

Add both to the map before `fromMap`, and remove both from the map that `toMap` returns before a write. For a Thing, call `thingFromStored(stored, id: ..., groupId: ...)` instead of `ThingFSMapper.fromMap`: it adds both and also reads the legacy fields of old documents (`priority` as the importance, the single `completionDate`), exactly as the app does. `test/fixtures/stored_documents.json` holds one full example of each document. `test/stored_schema_test.dart` pins those examples.

## Develop

Run these from `packages/things_core/`:

| Purpose | Command |
|---|---|
| Install deps | `dart pub get` |
| Codegen (after a model change) | `dart run build_runner build` |
| Format check | `find lib test -name "*.dart" ! -name "*.mapper.dart" -print0 \| xargs -0 dart format --set-exit-if-changed` |
| Analyze | `dart analyze --fatal-infos` |
| Tests | `dart test` |

The generated `*.mapper.dart` files are committed. Never edit them by hand.
