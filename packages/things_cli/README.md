# things (command-line program)

`things` lets a person or an AI assistant use their Things from a terminal. A Thing is something to do: a task, a habit, a reminder, an idea, or something to enjoy some day.

It logs in as you, reads your groups and Things, and picks the next Thing with the same rules as the web app. Every decision comes from the shared package `packages/things_core/`, so the CLI and the app always agree.

The program is pure Dart (no Flutter). It works with any Things instance: no Firebase project is built in.

## Install

Install `things` with one command. You do not need Dart. The script downloads the newest release for your system, checks its SHA-256 checksum, and installs it for your user only, with no admin rights. To update later, run `things update` (see [Update](#update)).

**Linux and macOS** (installs to `~/.local/bin`):

```bash
curl -fsSL https://raw.githubusercontent.com/guplem/Things/main/packages/things_cli/install.sh | sh
```

**Windows** (PowerShell; installs to `%LOCALAPPDATA%\Programs\things` and adds that folder to your user PATH):

```powershell
irm https://raw.githubusercontent.com/guplem/Things/main/packages/things_cli/install.ps1 | iex
```

Then open a new terminal and run `things --version`.

- **Systems.** Linux x64 and arm64, macOS on Apple silicon (arm64), and Windows x64. Windows on ARM runs the x64 binary through emulation. There is no binary for macOS on Intel: build it from source (see "Build from source").
- **PATH.** On Linux and macOS, if `~/.local/bin` is not on your PATH, the script prints the line to add to your shell profile.
- **Options.** Pass a version, a fork, or another folder:

  ```bash
  curl -fsSL https://raw.githubusercontent.com/guplem/Things/main/packages/things_cli/install.sh | sh -s -- --version 2026.1125.12 --repo you/Things --dir ~/bin
  ```

  ```powershell
  & ([scriptblock]::Create((irm https://raw.githubusercontent.com/guplem/Things/main/packages/things_cli/install.ps1))) -Version 2026.1125.12 -Repo you/Things -InstallDir C:\Tools\things
  ```

  The environment variables `THINGS_VERSION`, `THINGS_REPO` and `THINGS_INSTALL_DIR` do the same.
- **Private repository.** GitHub refuses an anonymous download from a private repository. Then the script uses the [GitHub CLI](https://cli.github.com) (`gh release download`) with your own login, if `gh` is installed and you ran `gh auth login`. To get the script itself from a private repository, use `gh` too. Run `gh auth login` first: without it, the second command fails with a message that does not say why.

  ```bash
  gh auth login
  gh api -H "Accept: application/vnd.github.raw" repos/guplem/Things/contents/packages/things_cli/install.sh | sh
  ```

  For a private repository, the line "The public download failed. Trying the GitHub CLI" is normal. The script then downloads the release with your `gh` login.

- **Releases.** The workflow `.github/workflows/cli-release.yml` publishes a release (tag `cli-v<version>`) after every change to `packages/` on `main`. Each release has one binary per system and `checksums.txt`. `things --version` prints the version. A build without a version (`dart run`, a local `dart compile exe`) prints `dev`.

### Update

```bash
things update --check   # only say whether a newer version exists
things update           # install the newest release over this program, then refresh the skills
things update --version 2026.1125.12   # install a given version, also an older one
```

- `things update` does what the install script does: it downloads the binary for your system and `checksums.txt` from the releases, checks the SHA-256 checksum, and only then replaces the program. A wrong checksum fails with `checksum_mismatch` and changes nothing. The checksum only proves that the binary matches the `checksums.txt` of the same release: it detects a broken download, not a compromised release, and it is not a signature. On Windows, it renames the running `things.exe` aside (Windows does not let a running program be overwritten) and deletes it at the next update.
- It updates from the repository that built the program, so a fork's program updates from the fork. `--repo <owner/name>` changes it. `--base-url <url>` downloads from a folder of binaries instead (a mirror). It must use `https`; plain `http` works only for `localhost` and `127.0.0.1`.
- **Private repository.** Like the install script, it falls back to the GitHub CLI (`gh`) with your own login, if `gh` is installed and you ran `gh auth login`. Otherwise it fails with `release_not_found` and says so.
- **Skills.** At the end, the new program rewrites every skill folder that `things agent-skill --out` wrote with the same configuration folder, and prints them. It covers only the configuration folder in use: the default one, or the one of `--config-dir`. For another assistant with its own folder, run `things agent-skill --refresh --config-dir <its folder>`.
- It never asks for admin rights. If your user cannot write in the program's folder, it fails with `install_dir_not_writable` and changes nothing: run it as the user who installed the program.
- A build without a version (`dev`) cannot update itself: install a release with the script. The install script also still works to update, and it stays the way to install the first time.

## Build from source

Run these commands from `packages/things_cli/`:

```bash
dart pub get
dart compile exe bin/things.dart -o things   # on Windows: -o things.exe
```

You can also run it without a build: `dart run bin/things.dart <command>`.

## Use

```bash
things login --instance https://your-things-site.example   # asks for the email and the password
things whoami
things groups
things logout
things --help                                               # every command also accepts --help
things --version                                            # print the version of this build
```

- `--instance` is the web address of a Things site on Firebase Hosting. The CLI reads the Firebase project id and web API key from `<instance>/__/firebase/init.json`. Firebase Hosting serves that address on every site ([reserved URLs](https://firebase.google.com/docs/hosting/reserved-urls)). If your site does not serve it, pass `--project-id` and `--api-key` instead. They are the values of `things/lib/global/firebase_options.dart` for the web. The address must use `https`, because the config that it serves decides which Firebase project receives your password. Plain `http` works only for `localhost` and `127.0.0.1` (for a local emulator).
- After the first login, `things login` with no instance option logs in to the same instance again.
- The account must have an email and a password. An account that uses only Google sign-in cannot log in with the CLI yet.

## Things

```bash
things list                              # your Things in all your groups, without deleted ones
things list --group Home --state ready   # filter by group (id or name) and state
things list --groups Home,Work           # the Things of several groups (ids or names, comma-separated)
things list --exclude-groups Work        # the Things of every group but these
things show g1/t1                        # one Thing: its state and every stored field
things next                              # the best Thing to do now
things next --minutes 20 --groups Home   # the same, with other inputs for this call only
things active                            # your active Thing in the app
things active --set g1/t1                # make this Thing your active Thing (--clear stops it)
things next --set-active                 # pick the best Thing and make it your active Thing
things add --group Home --name "Buy milk" --importance critical --duration-max 15
things edit g1/t1 --description "Step 2" --start 2026-03-01   # change only the given fields
things edit g1/t1 --clear finish,description                # remove values
things move g1/t1 --to Work                                 # move it to another group (it gets a new id)
things add --group g1 --name "Step 2" --depends-on g1/t1    # proposed only after g1/t1 is done (see "A chain of steps")
things edit g1/t2 --depends-on g2/t5 --remove-dependency g1/t1   # add and remove dependencies
things edit g1/t2 --need Car --remove-need n2               # set the group's Needs, by id or exact name
things edit g1/t1 --repetitions 3 --repetitions-unit week   # three times a week
things edit g1/t1 --schedule "mon-fri 18:00-20:30"         # only on weekday evenings (replaces every window)
things edit g1/t2 --dependency-rule g1/t1=fully-finished    # wait until g1/t1 has no repetition left
things settings                                             # the settings that the pick reads
things settings --session 90 --avoid-group Work            # start a 90-minute session, avoid a group
things complete g1/t1                    # done, like the Done button of the app
things reject g1/t1                      # not now, like the Reject button of the app
things reject g1/t1 --delete             # delete it instead (`things restore` brings it back)
things reject g1/t1 --need Car           # not now, because it needs the car (a reason of the app's rejection page)
things complete g1/t1 --at 2026-01-10    # done on a past date
things uncomplete g1/t1                  # remove the last completion (or --at <date>)
things list --state deleted              # the deleted Things
things restore g1/t4                     # restore a deleted Thing
things purge g1/t4 --yes                 # erase a deleted Thing for good
things snapshot --out ~/www/things.json --tz Europe/Madrid   # one JSON file for a dashboard (see "Snapshot format")
```

- **Thing argument.** `<thing>` is `groupId/thingId`, or a `thingId` that is unique among your groups. An unknown id fails with the code `thing_not_found`, and an id that exists in more than one group fails with `thing_ambiguous`. A group option takes a group id or its name. A name matches exactly first. Then the CLI accepts one name that differs only in case, surrounding space, emoji, brackets or quotes, so `"personal tasks"` finds `"Personal (Tasks) 🧔🏽"`. It keeps accents and other symbols: `"Cafe"` does not find `"Café"`, and `"C"` does not find `"C++"`. A command that deletes or removes data (`move --to`, and `group delete`, `leave`, `remove-member` and `remove-need`) accepts only the id or the exact name. An unknown group fails with `group_not_found`, which lists the closest names; two groups that match fail with `group_ambiguous`. Scripts and assistants should pass the id: a name can change. `--groups` and `--exclude-groups` split their value at each comma, so pass a group whose name holds a comma by its id.
- **States** (`--state`), with the names of the app:
  - `ready`: the Thing can be done now. `blocked`: it cannot, and `blockReason` says why (`startDate`, `deletion`, `schedule`, `time`, `nextExecution`, `completion`, `recentRejection`, `dependency`).
  - `not-started`, `ongoing`, `temporarily-finished`, `fully-finished`: how much of it is done.
  - `deleted`: in the app's bin. `all`: every Thing. Without `--state`, `list` shows every Thing that is not deleted.
- **Time.** "Ready" depends on the time that you have. Like the app, the CLI uses what is left of the session that you started in the app.
- **`next`** uses your settings from the app: session time, avoided groups and how to avoid them, and minimum importance. Like the app, it never picks a Thing that needs a Need that you marked as unmet. `--minutes`, `--groups` and `--exclude-groups` change the inputs for this call only and are never stored. `--session-start` marks the first pick of a new session: like the app's session start, it then prefers a short Thing when your setting "start with a short task" is on. `timeZone` and `utcOffsetMinutes` name the zone of the run. When no Thing fits, `reason` is `noAvailableTime` (no session time left and no `--minutes`) or `nothingAvailable`, and `nextAvailableAt` tells when a repeating Thing becomes available again, if one does. `heldBackByUnmetNeeds` counts the Things that only a Need marked as unmet holds back.
- **Links.** Each Thing has a `url` to open it in the web app (`<instance>/#/thing/<groupId>/<thingId>`). There is no `url` when you logged in with `--project-id` and `--api-key` only.
- **Writes like the app.** Each change comes from the same core function as in the app (`ThingMutations`, `UserMutations`) and goes out as a partial update with a Firestore update mask, so the CLI never overwrites a field that it did not mean to change.
  - A command that writes two documents (the Thing and your active Thing) sends both in one atomic commit: both happen or neither does.
  - When a write rewrites a list from the copy that the command read (the completion dates in `complete`; a group's Needs, the dependants' dependencies and the original Thing in `move`), it also requires that the document did not change since the read. If someone changed it in between, the command fails with `concurrent_change` and writes nothing: run it again.
  - Each update requires its document to exist, like the app's updates. A Thing that was deleted after the command read it fails with `thing_not_found`, and nothing is written. The CLI never creates your user document: the app creates it with all your default settings when you first log in. Until then, `next --set-active` fails with `user_not_found`.
  - `complete` adds now to the completion dates. `reject` records now as the last rejection, so the Thing is not picked again for 15 minutes. `reject --delete` deletes the Thing instead, like the delete choice of the app's rejection page.
  - When the Thing is your active Thing, `complete`, `reject` and `reject --delete` also clear your active Thing, as the app does. `next --set-active` stores the picked Thing as your active Thing.
  - `add` starts from the app's defaults (importance `mandatory`, 0 to 5 minutes, done once) and checks the app's rules: a name or a description, and no impossible or circular dependencies (code `invalid_thing`). `--importance` takes one of the app's four levels: `negligible`, `desirable`, `mandatory` or `critical`. The app's slider stores exactly 0, 1/3, 2/3 or 1, so the CLI stores the exact value of the level and refuses a number. `--start` and `--finish` take a date or a date and time; without an offset, they are that wall-clock time in the zone of the run (see "Time zone"). The CLI stores every date as UTC text with `Z`, the same text as the app for the same moment. The app's rejection page can also change a Thing's duration, schedule, frequency or importance before the rejection; run `edit` for those changes.
- **`edit`** changes only the fields that you pass: `--name`, `--description`, `--importance`, `--duration-min`, `--duration-max`, `--start`, `--finish`, the frequency and the weekly schedule. `--clear` removes the description, the start or finish date, or the weekly schedule, as the app's editor can. Like the editor, `edit` stores the trimmed text, and an emptied name or description as `""`. It writes exactly the changed fields plus `updateDate`, like the app's single-field changes, and a new importance also clears the old `priority` field, as the app does. It checks the same rules as the app's Thing editor (`invalid_thing`). An `edit` with nothing to change is a usage error; an `edit` whose values equal the stored ones writes nothing and reports `"changedFields": []`.
- **Dependencies.** `--depends-on <thing>` (on `add` and `edit`, repeatable) makes a Thing wait for another one, also in another of your groups. Like the app's editor, a dependency counts as met when the other Thing is finished for now (`temporallyFinished`); a dependency that the app set to "fully finished" keeps that rule. `edit --remove-dependency <thing>` removes one, also when the other Thing no longer exists. The CLI checks the core's rules before any write: a Thing cannot depend on itself and no circle is allowed (`dependency_cycle`), and an unknown dependency to remove fails with `dependency_not_found`. The write is the app's: `dependencies` and `updateDate`, only if the Thing did not change since the read.
- **Frequency.** `--repetitions <n>` (1 or more) times per `--repetitions-unit` (`total`: that many times ever; `any-time`: no limit; or `hour`, `day`, `week`, `month`, `year`), and `--wait <n>` (0 or more) `--wait-unit` (`minute` to `year`) after each completion, on `add` and `edit`. The app writes the four frequency fields and the finish date together (`frequencyChange`); so does the CLI, whenever one of the five changes. When a Thing that now repeats forever has dependants that need it fully finished, `edit` saves, like the app, and lists them in `warnings`.
- **Time zone.** The CLI never uses the time zone of the machine that runs it: a server in UTC must not check your "09:00-17:00" window in UTC. The only source of the zone is the `--tz <zone>` option, which every command accepts. There is no default zone and no environment variable for it, so each call says which zone it means.

  A zone is an IANA name such as `Europe/Madrid`, in any case (right for daylight saving on any date; the program holds the zone database), `UTC` (or `Z`), or a fixed offset such as `+01:00`. A fixed offset has no summer time, so pass the IANA name whenever you know the place. An unknown zone fails with `time_zone_unknown`, on every command. When you travel, pass your current zone with `--tz`.

  A command fails with `time_zone_required`, before it reads or writes anything, when it needs a zone and has no `--tz`. Its message says how to fix the call. Every command that reads your Things needs one, because a day, a week, a schedule window and a date without an offset depend on the zone, and the CLI reads every stored date in it. Only the commands that never read a Thing need no zone: `login`, `logout`, `whoami`, `groups`, `group create`, `group allowed-me`, `allow-list`, `agent-skill` and `update`.

  A weekly schedule stores wall-clock times with no zone, like the app: the CLI checks and writes them in the zone of the run. A date with an offset (`2026-12-01T09:00+01:00`, or `Z`) is that moment. A date without one (`2026-12-01`, `2026-12-01T09:00`) is that wall-clock time in the zone of the run. A wall-clock time that does not exist (the clocks skip it at a daylight-saving change) or that happens twice (the clocks repeat it) fails with `local_time_invalid`; add the offset of the moment that you mean. The JSON output keeps every time in UTC; `whoami`, `next` and the snapshot name the zone (`timeZone`, `utcOffsetMinutes`, both null in `whoami` when no zone is set). The text output prints times in the zone of the run, with the zone named, for example `2026-01-01T13:00:00.123+01:00 (Europe/Madrid)`; `uncomplete --at` takes that text back. Like the app, the CLI records moments to the millisecond, and `--at` matches a completion to the millisecond.
- **Weekly schedule.** `--schedule "<days> <HH:MM>-<HH:MM>"` (on `add` and `edit`, repeatable) sets a time window, in the zone of the run (see "Time zone"), when Things may propose the Thing. Days: `mon` to `sun`, ranges such as `mon-fri`, `weekdays`, `weekends`, `daily`, separated by commas. The end must be after the start. On `edit`, the windows replace every window of the Thing; a window that stays the same keeps its id. `edit --clear schedule` removes the schedule. The write is `weeklySchedule` and `updateDate`, only if the Thing did not change since the read.
- **Dependency rule.** `--depends-on-fully <thing>` (on `add` and `edit`) adds a dependency that is met only when the other Thing is fully finished, and on `edit` it also changes the rule of an existing dependency. `edit --dependency-rule <thing>=fully-finished` or `=temporarily-finished` changes the rule of an existing dependency, like the app's switch. A Thing that repeats forever can never be fully finished, so that rule on it fails with `dependency_incompatible`.
- **Needs.** `--need <id or name>` (on `add` and `edit`, repeatable) and `edit --remove-need` set the Needs of the Thing's group (see `things group needs`; an unknown one fails with `need_not_found`, and a name that two Needs share fails with `need_ambiguous`). `--remove-need` matches the value that the Thing stores, so it also removes a Need that the group no longer defines; a Need that the Thing does not have fails with `need_not_found`. The write is the app's: `needs` and `updateDate`, with the same check.
- **`settings`** shows the settings that the pick of the next Thing reads, and changes them with the app's writes: `--session <minutes>` starts a session of that length now (0 ends it; `sessionDuration` and `sessionStart`); `--avoid-group` and `--prefer-group` (repeatable) change the avoided groups, and `--avoidance deprioritize|avoid|completely-avoid` how the pick treats them; `--group <group> --unmet-need <need>` and `--met-need <need>` change the unmet Needs of one group, and `--clear-unmet-needs` marks every Need as met, like the start of a session in the app; `--minimum-importance <level>`; `--start-with-short-task` or `--no-start-with-short-task`. A value equal to the stored one writes nothing. The avoided groups and the unmet Needs are written only if your user document did not change since the read. Like the app, a change keeps your active Thing: run `next --set-active` for a new one. The appearance settings and the automatic-deletion delays stay in the app: they do not change the pick.
- **`active --set <thing>`** makes that Thing your active Thing, like the app's Thing preview, and **`active --clear`** stops the active Thing, like the app's hub (the core's `setActiveThing`). A deleted Thing cannot be set.
- **`complete --at <date>`** records a completion at a past date, like the app's completion calendar (a future date is a usage error). **`uncomplete`** removes the last completion, or the one at `--at <date>` (a date that is not a completion fails with `completion_not_found`). Both rewrite `completionDates` only if the Thing did not change since the read.
- **`restore`** restores a deleted Thing, like the app's restore button (`deletionDate` and `updateDate`); a Thing that is not deleted stays as it is. **`purge <thing> --yes`** erases a deleted Thing for good, like the app's delete button on a deleted Thing: it removes the dependencies on it from its dependants (`dependencies` and `updateDate` of each, with a precondition, where the app writes the whole document) and deletes the document, in one commit. Without `--yes` it fails with `confirmation_required` and says how many Things lose a dependency; a Thing that is not deleted fails with `thing_not_deleted`.
- **Rejection reasons.** `reject` takes the reasons of the app's rejection page as options, and changes the Thing before it records the rejection: `--need`, `--depends-on`, `--depends-on-fully`, `--duration-min`, `--duration-max`, `--start`, `--schedule`, the frequency options and `--importance`. Like the app, a frequency that repeats ("too often") also records a completion now when the Thing is not already done, so it comes back after its wait (`ThingMutations.rejectionFrequencyMeansDone`); a new Need becomes unmet for you, new durations shorten a longer session to the Thing's expected duration, and a new importance above your minimum importance becomes the new minimum (`UserMutations.rejectionChanges`). The CLI sends one update of the Thing and one of your user document in one commit. `--delete` takes no reason.
- **`move`** moves a Thing to another of your groups, like the app's move: the Thing is created in the target group with a new id, its Needs are matched by name (a Need that the target group lacks is added to it), the Things that depend on it and your active Thing point to the new id, and the original is deleted. The CLI does all of this in one atomic commit, so a failure moves nothing. A move that needs more than 500 writes (the limit of one commit) fails with `too_many_writes` before any write.
- **No automatic clean-up.** The read commands never write. The app also deletes old finished Things automatically when it loads them; the CLI does not.

### The Thing object

`list`, `show`, `next`, `active`, `add`, `complete`, `reject` and `snapshot` describe a Thing with the same object:

| Field | Type | Meaning |
|---|---|---|
| `id`, `groupId` | string | The ids of the Thing and of its group. |
| `groupName` | string or null | The name of the group. |
| `name`, `description` | string or null | As in the app. |
| `importance` | number | The stored value: 0, 1/3, 2/3 or 1 for a Thing set in the app. |
| `importanceLevel` | string | The app's label for it: `negligible`, `desirable`, `mandatory` or `critical`. |
| `durationMinimumMinutes`, `durationMaximumMinutes` | number | How long it takes, in minutes. |
| `state` | `"ready"` or `"blocked"` | Whether it can be done now, with the time that you have. |
| `blockReason` | string or null | Why it is blocked: `startDate`, `deletion`, `schedule`, `time`, `nextExecution`, `completion`, `recentRejection`, `dependency`. |
| `completion` | string | `notStarted`, `ongoing`, `temporarilyFinished` or `fullyFinished`. |
| `deleted` | boolean | Whether it is in the app's bin. |
| `dependencies` | list | The Things that it waits for: `thingId`, `groupId`, `name` (null when you cannot read that Thing), `completionCriteria` (`temporallyFinished` or `fullyFinished`) and `completed`. A Thing that you cannot read counts as completed, as in the app. |
| `needs` | list | Its Needs: `id` and `name` (null when the group no longer defines it). |
| `startDate`, `finishDate` | string or null | Not before this moment, and the deadline (or the end of the repetitions), in UTC. |
| `weeklySchedule` | list | The time windows: `id`, `days` (`mon` to `sun`), `start` and `end` (`HH:MM`, wall-clock time in the zone of the run). Empty when the Thing has no schedule. |
| `frequency` | object | `repetitions`, `repetitionsUnit`, `wait` and `waitUnit`, with the names of the options. |
| `completionDates`, `lastRejection` | list, string or null | When it was done, and when it was last rejected, in UTC. |
| `nextExecutionDate` | string or null | The next time that a repeating Thing can be done, when that is in the future (UTC, ISO 8601). |
| `url` | string | The link that opens the Thing in the web app. Absent when no instance URL is stored. |

### A chain of steps

For a long matter, make one Thing per step, each one depending on the steps before it. Things then proposes only the step whose earlier steps are done, and completing a step unblocks the next one.

```bash
things add --group g1 --name "Ask for the quote" --json       # prints "groupId/thingId" of the new Thing: g1/a1
things add --group g1 --name "Sign the contract" --depends-on g1/a1 --json   # g1/a2
things add --group g1 --name "Pay the deposit" --depends-on g1/a2 --json
things next --groups g1                                       # proposes "Ask for the quote"
things complete g1/a1                                         # now "Sign the contract" can come next
```

## Groups

```bash
things groups                                       # the groups that you are a member of
things group create --name "Garden" --description "Outside"   # you are the only member; prints its url
things group edit g1 --name "Home 🏠" --description ""         # only the given fields; "" empties the description
things group members g1                             # who is in the group
things group allowed-me                             # the people who allowed you to add them
things group add-member g1 --email ann@example.com --email bob@example.com   # at most 5 at once
things group remove-member g1 --member <uid> --yes  # the uid comes from `things group members`
things group leave g1 --yes                         # only when the group has other members
things group delete g1 --yes                        # only when you are the only member
things group needs g1                               # the group's Needs (what a Thing can need, like a car)
things group add-need g1 --name "Car"               # reuses a Need with the same name
things group remove-need g1 --need <id or name> --yes
things allow-list list                              # the emails that may add you to a group
things allow-list add ann@example.com
things allow-list remove ann@example.com
```

Each command writes what the app writes, from the same core functions (`GroupMutations`, `GroupMembership`, `UserDirectory`):

- **`create`** stores a new group with a new id, a `creationId`, the trimmed name and description, you as the only member and no Needs. It writes nothing else.
- **`edit`** sends only the changed fields with an update mask, like the app's group page. An emptied description is stored as `""`, like the app's form.
- **`delete`** deletes the group and all its Things, like the app (`GroupDeletion` in the core). Like the app, it is offered only to the last member (otherwise `group_has_members`). The order is:
  1. The Things in other groups that depend on the group lose those dependencies. Each write needs the Thing to be unchanged since the load. If one changed, the CLI reads it again and keeps the new change. It skips a Thing that someone deleted meanwhile.
  2. The group's Things go in commits of at most 10 Thing writes. Then the CLI lists the group again and deletes any Thing that someone added meanwhile. If Things keep appearing, it stops with `concurrent_change` and keeps the group.
  3. The last commit updates your user document and deletes the group. It removes the group from your avoided groups and unmet Needs with field-level writes. It clears your active Thing when it is in the group, only if your user document is unchanged since the load.

  A run that stops halfway leaves the group with the Things that are left, and you can run the command again to finish. The JSON result has `thingsDeleted` and `dependantsUpdated`. The confirmation message gives both counts.
- **`leave`** and **`remove-member`** remove a uid from `members` with an array remove, only if the group did not change since the command read it (`concurrent_change`), so two members who leave at once cannot empty the group. `leave` refuses the last member (`last_member`): delete the group instead.
- **`add-member`** adds people with an array union on `members`. You can add only a person who allowed your email: `allowed-me` reads them with the same query as the app. Your email must be verified (`email_not_verified`); an email that did not allow you fails with `not_allowed`; more than 5 new people at once fail with `too_many_members`. Nothing is written in these cases.
- **`members`** reads each member's public profile. A member without one shows "Has not opened the app since the last update", like the app.
- **`add-need`** adds a Need with an array union. **`remove-need`** takes the Need's id or exact name. It writes the whole Needs list, like the app's group page, and only if the group did not change since the command read it (`concurrent_change`). Like the app, it counts the Things that use the Need and are neither deleted nor fully finished. The Things that use the Need keep its id.
- **`allow-list add`** stores the normalized email with your own email as `ownerEmail`, like the app's Settings. `remove` deletes the entry and succeeds also when it is already gone.
- **Confirmation.** `delete`, `leave`, `remove-member` and `remove-need` need `--yes`. Without it they fail with `confirmation_required` (exit code 64) and write nothing. The message names the group with its id and says what is lost (for `delete`: the Things that it deletes and the dependencies that it removes). An assistant shows it to the person and passes `--yes` only after the person agrees.

## Snapshot format

`things snapshot --out <file> [--limit <n>]` writes one JSON file for a read-only dashboard. It reads your data and writes nothing to Firestore. The CLI writes the file atomically (to a temporary file, then a rename), so a reader never sees half a file. If the write fails, the CLI deletes the temporary file. The file has the default permissions, so a web server can read it. It holds no token, no API key and no email.

Like every command that shows the state of a Thing, it needs your time zone: pass `--tz <zone>`, for example `things snapshot --out ~/www/things.json --tz Europe/Madrid`. Run it on a schedule (for example with `cron`) to keep a dashboard up to date. A dashboard that runs the CLI itself can pass `--out -` instead (`things snapshot --out - --tz Europe/Madrid`): the CLI then prints the document on stdout (the same content as the file, with a final line break, also with `--json`) and writes no file. Errors still go to stderr with a non-zero exit code. Version 1 has these fields, in this order:

| Field | Type | Meaning |
|---|---|---|
| `version` | number | The format version, now `1`. A new version means that a field was removed or changed; new fields can appear without a new version. |
| `generatedAt` | string | When the CLI wrote the file (UTC, ISO 8601). |
| `timeZone`, `utcOffsetMinutes` | string, number | The zone of the run (see "Time zone"), in which the CLI read the weekly schedules and the days: an IANA name such as `Europe/Madrid`, `UTC`, or an offset such as `+01:00`. `utcOffsetMinutes` is its offset from UTC at `generatedAt`. |
| `instanceUrl` | string or null | The web address of your Things instance. |
| `availableMinutes` | number | The time left in your session, in minutes. `state` and `nextThing` use it. |
| `activeThing` | Thing or null | Your active Thing. |
| `activeThingSince` | string or null | When it became active (UTC, ISO 8601). |
| `nextThing` | Thing or null | The Thing that `things next` would pick now. |
| `nextThingReason` | string or null | Why `nextThing` is null: `noAvailableTime` or `nothingAvailable`. |
| `nextAvailableAt` | string or null | When a repeating Thing becomes available again, if one does (UTC, ISO 8601). |
| `groups` | list | Each of your groups: `id`, `name`, `url` (absent without an instance URL), and `readyThingCount`. |
| `readyThingCount` | number | How many Things are ready to do in total. |
| `readyThingsTruncated` | boolean | True when `--limit` (default 50) left some of them out. |
| `readyThings` | list of Thing | The Things ready to do, sorted by group name, then by Thing name, as in `things list --state ready`. |

### Scripts and AI assistants

- Add `--json` to any command. Then stdout gets exactly one JSON document and nothing else.
- An error goes to stderr with a non-zero exit code. With `--json`, the error is `{"error": {"code": "...", "message": "..."}}`. The `code` values are stable: see `lib/src/cli_exception.dart`. Some errors add fields: `not_logged_in` adds `configDir`, the configuration folder that the CLI read. If you logged in with `--config-dir` or `THINGS_CONFIG_DIR`, and `configDir` is another folder, pass the same folder again.
- The exit code is `64` for a wrong command line (including a missing or unknown time zone) and `1` for every other error.
- Pass the person's current zone with `--tz <zone>` on every call (see "Time zone"). The CLI never uses the zone of the machine and has no default zone, so a script that passes none fails with `time_zone_required`; add `--tz <zone>` to fix it.
- To log in without a terminal, pipe the password: `printf '%s\n' "$THINGS_PASSWORD" | things login --email me@example.com --password-stdin --json`.

The CLI never takes the password as an argument, because a shell keeps the arguments in its history and other users can see them in the process list.

### Two accounts on one computer

Each configuration folder holds one login. Select a folder in this order of priority:

1. the `--config-dir <folder>` option;
2. the `THINGS_CONFIG_DIR` environment variable;
3. the platform default: `%APPDATA%\things` on Windows, `$XDG_CONFIG_HOME/things` or `~/.config/things` on Linux and macOS.

For example, give each install its own `THINGS_CONFIG_DIR`.

## Use Things with an AI assistant

An AI assistant that can run programs on your computer can use your Things through `things`. A skill teaches it how: what a Thing is, which command to run when, that `things next` (not the assistant) picks what to do, and when to ask you first.

1. **Install the program** with the one-line command of [Install](#install). It needs no Dart. Later, `things update` updates it (see [Update](#update)).
2. **Log in yourself**, in a terminal: `things login --instance https://your-things-site.example`. Never give your password to the assistant. If the assistant uses its own configuration folder, add the same `--config-dir` (see "Two accounts on one computer").
3. **Add the skill:** `things agent-skill --out <the assistant's skills folder>/things`, with the same `--config-dir` as the login. It writes `SKILL.md` in the common skill format (front matter with `name` and `description`), and remembers the folder in that configuration folder. `things update` then rewrites it, so the skill stays in step with the program. `things agent-skill --refresh` rewrites the remembered folders without an update.
4. **Name Things as your task app** in your own rules for the assistant. Without that, the assistant does not use the skill.

The skill's source is [`agent_skill/things/SKILL.md`](agent_skill/things/SKILL.md).

### Two assistants on one computer

Two people can each connect their own assistant on one computer:

- **The program is shared.** Install it once for the computer user. One update serves both assistants.
- **The login is per assistant.** Give each assistant its own configuration folder with `--config-dir`. Each person types their own password in `things login`.
- **The skill is per assistant.** Write it into the skills folder of each assistant, with that assistant's `--config-dir`.
- **After an update**, `things update` refreshes the skills of one configuration folder only. Refresh the other one with `things agent-skill --refresh --config-dir <the other assistant's folder>`.

Check each login with its folder:

```bash
things whoami --config-dir <the assistant's folder>
things groups --config-dir <the assistant's folder>
```

### Eva

[Eva](https://github.com/guplem/eva) is an AI assistant. Each Eva has an instance name (`<name>` below) and its own home folder: `~/.config/eva-<name>` on Linux and macOS, `%APPDATA%\eva-<name>` on Windows. Its vault is the folder that `eva status --instance <name>` shows. Eva loads skills from `<vault>/.eva/skills/`.

1. Run the install command (step 1 above), once for the computer user.
2. Log in for this Eva. The person who uses it types their own password. On Linux and macOS:

   ```bash
   things login --config-dir ~/.config/eva-<name>/things --instance <your Things address>
   ```

   On Windows (PowerShell): `things login --config-dir "$env:APPDATA\eva-<name>\things" --instance <your Things address>`.
3. Add the skill: `things agent-skill --out <vault>/.eva/skills/things --config-dir ~/.config/eva-<name>/things` (on Windows, the folder of step 2).
4. In your vault's personal rules, set "The task app" to Things.

Inside Eva, the skill uses `$EVA_HOME/things`, which is the same folder. That variable exists only in Eva's own processes, so write the full folder in your terminal. For a second Eva on the same computer, repeat steps 2 to 4 with its name and vault.

To update: `things update --config-dir ~/.config/eva-<name>/things` updates the program and rewrites this Eva's skill. For each other Eva, run `things agent-skill --refresh --config-dir ~/.config/eva-<other name>/things`.

## Security

### What the CLI stores, and where

The CLI never stores the password. After a login, it writes `credentials.json` in the configuration folder. The file holds:

- the instance address, the Firebase project id, and the web API key (public values that every visitor of the site can read);
- your uid and email;
- the **refresh token**, a long-lived secret that gets new ID tokens;
- the last **ID token** and its expiry time. An ID token is valid for one hour. The CLI reuses it until one minute before it expires, then gets a new one with the refresh token.

The CLI writes the file atomically (to a temporary file, then a rename). On Linux and macOS, only your user can read the file (mode `600`), and a folder that the CLI creates is mode `700`. On Windows, the default `%APPDATA%` folder is private to your user account. If you choose another folder with `--config-dir` or `THINGS_CONFIG_DIR`, make sure that other users cannot read it.

Anyone who can read `credentials.json` can act as you on the instance, until you revoke the access. The CLI never prints a token, in text or in `--json` output.

`things agent-skill --out` also writes `agent-skills.json` in the configuration folder. It holds the list of skill folders that `things update` and `things agent-skill --refresh` rewrite. It holds no secret.

### Access rules

The CLI talks to Firebase with your own ID token, like the web app. So the Firestore security rules (`things/firestore.rules`) decide what you can read and write, exactly as in the app. The CLI uses no admin key and no service account.

### Revoke access

- `things logout` deletes `credentials.json` from this computer. It does not invalidate a copy of the token that someone else took.
- To revoke every login everywhere, change your password in the app. Firebase then rejects all refresh tokens of your account, and each CLI fails with the error code `session_expired` within one hour, when its cached ID token expires.

## Develop

- Tests: `dart test`. They are pure Dart and never call the network. `CliContext` (`lib/src/cli_context.dart`) holds the HTTP client, the clock, the file system, the environment, and the terminal, and the tests replace each one with a fake (`test/support/fakes.dart`).
- All checks, like CI: `../check.sh` (format check, `dart analyze --fatal-infos`, `dart test` for every package under `packages/`; the tests run twice, the second time with `TZ=Europe/Madrid`, so a date that depends on the zone of the machine fails).
- Agent skill: edit `agent_skill/things/SKILL.md`, then run `dart run tool/embed_agent_skill.dart`. It copies the skill into `lib/src/agent_skill/agent_skill_files.dart`, which the program writes with `things agent-skill`. `test/agent_skill_test.dart` fails while the copy is stale, and when the skill names a command, option, state, importance level or error code that the program does not have.
- Lints: `analysis_options.yaml` includes the shared repository rules from `analysis_options.shared.yaml` at the repository root.
- To add a command, subclass `ThingsCommand` (`lib/src/commands/things_command.dart`), return a `CommandOutput` from `execute()`, throw a `CliException` for an error, and register the command in `lib/src/cli_runner.dart`. Use `firestore()` for an authenticated Firestore client.
