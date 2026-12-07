---
name: things
description: Use the person's Things through the `things` command-line program. A Thing is anything to do (a task, a habit, a reminder, an idea, or something to enjoy some day, such as a game or a film). Use this skill when the person asks what to do now or next, wants to see, add, complete or reject a Thing, or mentions their Things, their groups, a project, or their task app.
---

# Things

## What Things is

- A **Thing** is something to do. It can be a task, a habit, a reminder, an idea, or something to enjoy some day (a game, a film, a trip). Never call every Thing a "task".
- A **group** holds Things, for example "Home" or "Work". A person can share a group with other people.
- Things chooses the next Thing with its own algorithm. The algorithm uses importance, deadlines, schedules, repetitions, dependencies and the person's settings. **Ask Things with `things next`. Never rank Things by your own judgement.**

## How to call the program

- Run `things <command> --json` every time, and read the JSON that it prints. Never parse the text output.
- An error goes to stderr as `{"error": {"code": "...", "message": "..."}}`, with a non-zero exit code. Some errors add fields, for example `configDir` on `not_logged_in`. The section "Errors" says what to do for each code.
- `things <command> --help` holds the full reference of each command. Read it when you need an option that this skill does not name.
- **Pass the person's time zone on every call:** `--tz <IANA zone>`, for example `--tz Europe/Madrid`. Take the zone from what you know of where the person is now; when they travel, use where they are today. Use the IANA name of the place, not an offset such as `+01:00`: an offset has no summer time. When you do not know the zone, ask the person. Never invent a zone, and never use the zone of the computer that runs the program. Things reads schedules, days and dates without an offset in that zone.
- **One login per assistant.** When your host gives you your own home folder, pass `--config-dir <your home>/things` on every call. Eva: pass `--config-dir "$EVA_HOME/things"`. Two assistants on one computer must not share a login.

## Ask before a change that loses data

Five commands delete or remove data: `things purge`, `things group delete`, `things group leave`, `things group remove-member` and `things group remove-need`. For each one:

1. Run the command **without** `--yes`. It changes nothing and fails with `confirmation_required`.
2. Read the message. It names the group with its id and says what is lost (for `delete`: how many Things it deletes for good, and how many Things in other groups lose their dependencies on them).
3. Show that message to the person and ask.
4. Run the same command again with `--yes` only after the person agrees.

The group commands accept only a group id or an exact name, never a loose name.

## Which command to use

| The person wants to | Run |
|---|---|
| know what to do now | start a session, then `things next --session-start --set-active --json` (see "What should I do now?") |
| see their Things | `things list --json`, with `--groups <a,b>` or `--exclude-groups <a,b>` (group ids) and `--state <state>` |
| see one Thing in full | `things show <groupId/thingId> --json` |
| know their active Thing (the one that the app shows now) | `things active --json` |
| make a chosen Thing active, or stop the active Thing | `things active --set <groupId/thingId> --json`, `things active --clear --json` |
| see their groups | `things groups --json` |
| see or change the settings of the pick (session, avoided groups, unmet Needs, minimum importance) | `things settings --json`, with the options of `things settings --help` |
| add a Thing | `things add --group <group id> --name <text> --json` |
| change a Thing | `things edit <groupId/thingId> --description <text> --json` (any field of `add`) |
| move a Thing to another group | `things move <groupId/thingId> --to <group id> --json` |
| mark a Thing as done | `things complete <groupId/thingId> --json` |
| say "not now" to a Thing | `things reject <groupId/thingId> --json` |
| delete a Thing | `things reject <groupId/thingId> --delete --json` |
| see, restore or erase deleted Things | `things list --state deleted --json`, `things restore <groupId/thingId> --json`, `things purge <groupId/thingId> --json` (ask first, see above) |
| record a past completion, or undo one | `things complete <groupId/thingId> --at <date> --json`, `things uncomplete <groupId/thingId> --json` (the last one, or `--at <date>`) |
| create a group | `things group create --name <text> --description <text> --json` |
| rename a group or change its description | `things group edit <group id> --name <text> --description <text> --json` |
| see who is in a group | `things group members <group id> --json` |
| add people to a group | `things group add-member <group id> --email <email> --json` (repeat `--email`, at most 5) |
| see who they can add | `things group allowed-me --json` |
| remove a member, leave or delete a group (ask first, see above) | `things group remove-member <group id> --member <uid> --json`, `things group leave <group id> --json`, `things group delete <group id> --json` |
| see, add or remove the Needs of a group (what a Thing can need, like a car) | `things group needs <group id> --json`, `things group add-need <group id> --name <text> --json`, `things group remove-need <group id> --need <id> --json` (ask first, see above) |
| let a person add them to a group | `things allow-list add <email> --json` (also `things allow-list list` and `things allow-list remove <email>`) |

- States for `--state`: `ready`, `blocked`, `not-started`, `ongoing`, `temporarily-finished`, `fully-finished`, `deleted`, `all`. Without `--state`, `list` shows every Thing that is not deleted.
- Refer to a Thing as `groupId/thingId`. Take both ids from an earlier result.
- **Use the group id in commands, never the group name.** A name can change and can hold emoji. Take the id from `things groups --json`, or from the group link that the person's notes keep for a project (the last part of the `url`). Use the name only when you talk to the person.

## "What should I do now?"

Start a session first, like the app does when the person starts one. The app then makes the best Thing the active Thing at once, without a question. Do the same.

1. **Groups.** Run `things groups --json`. Ask the person which groups they want to work on now. Every other group becomes an avoided group. When the person's rules do not say how to treat avoided groups, ask: `deprioritize` (a little less), `avoid` (only when nothing else fits) or `completely-avoid` (never).
2. **Needs.** Run `things group needs <group id> --json` for each chosen group. When a chosen group has Needs, ask which of them the person lacks now (for example "no car today"). These Needs become unmet. When no chosen group has Needs, mark every Need as met.
3. **Minimum importance.** Ask for the lowest importance that Things may propose: `negligible`, `desirable`, `mandatory` or `critical`.
4. **Session length.** Ask how many minutes the person has. You may take this time from their calendar.
5. **Store the answers** in one call. Repeat `--prefer-group` for each chosen group and `--avoid-group` for each other group:
   `things settings --prefer-group <group id> --avoid-group <group id> --avoidance <type> --clear-unmet-needs --minimum-importance <level> --session <minutes> --json`
   `--clear-unmet-needs` marks every Need of every group as met, like the app. Then, for each chosen group with Needs that the person lacks, run `things settings --group <group id> --unmet-need <need id> --json` (repeat `--unmet-need`).
6. **Pick and set active:** run `things next --session-start --set-active --json`. Things picks the Thing with the highest priority, and a short Thing first when the person's setting "start with a short task" is on. The Thing becomes the person's active Thing in the app. Do not ask the person before this step.
7. Show the Thing with its name, group and `url`.

- Ask only for what you do not know. When the person's rules or words already answer a step, use that answer.
- Do not pass `--groups` or `--exclude-groups` here: the avoided groups of step 5 hold the choice of groups, like in the app.
- When the person does not want the Thing now, run `things reject <groupId/thingId> --json`, then `things next --set-active --json`.
- For the next Thing in the same session (for example after `things complete`), run `things next --set-active --json`, without `--session-start`.
- A settings change keeps the active Thing. Run `things next --set-active --json` after it when the person wants a new Thing.

When `thing` is null, read `reason`: `noAvailableTime` means that the session has no time left (ask how much time they have, run `things settings --session <minutes> --json`, then step 6). `nothingAvailable` means that nothing fits now; give `nextAvailableAt` when it is not null. When `heldBackByUnmetNeeds` is above 0, tell the person that this many Things wait for a Need that they marked as unmet. `things settings --group <group id> --met-need <need id> --json` marks it as met again.

## Groups and projects

- "What should I do next on project X?" means the project's group: run `things next --groups <group id> --json`.
- When a project has no group yet, create one with `things group create --name <project name> --json`. Give the person the `url` of the result, and keep it with the project so that you can find the group id later.
- `delete` works only when the person is the only member. With other members, the person leaves the group instead. Like in the app, it also deletes every Thing of the group for good, and a Thing in another group that depends on them loses that dependency. If a run stops halfway, the group still exists with the Things that are left: run the command again to finish.
- To add a person, that person must first allow the person you help: in the app's Settings, or with `things allow-list add <email>`. `things group allowed-me` lists who did.

## Writing

- **Add:** choose the group from the person's own rules about what goes where. When no rule fits, ask. Set `--importance` with a level name: `negligible`, `desirable`, `mandatory` (the default) or `critical`. Optional: `--description`, `--duration-min` and `--duration-max` in minutes, `--start` and `--finish` dates, read in the `--tz` zone.
- **Repeat:** `--repetitions <n> --repetitions-unit <unit>` (units: `total`, `any-time`, `hour`, `day`, `week`, `month`, `year`), and `--wait <n> --wait-unit <unit>` after each completion. Example, three times a week: `--repetitions 3 --repetitions-unit week`. A finish date of a repeating Thing ends the repetitions.
- **Weekly schedule:** `--schedule "mon-fri 09:00-17:00"` (repeatable) limits when Things may propose it. On `edit`, it replaces every window; `--clear schedule` removes them. Things checks the windows in the `--tz` zone.
- **Needs:** pass `--need <id>` on `add` or `edit` (repeatable) when a Thing needs something that the group defines, for example a person who must be present. `things group needs <group id> --json` lists them. `edit --remove-need` removes one.
- **Edit:** pass only the fields that change; the others stay. To remove a value, pass `--clear` with one or more of: `description`, `start`, `finish`, `schedule`. Keep a long-running Thing up to date this way: write the current step in `--description`, and move `--start` while the matter waits for someone.
- **Warnings:** when a result has `warnings`, show them to the person.
- **Move:** confirm with the person first. The Thing gets a new id: use the `thing` of the result from then on. Its Needs, the Things that depend on it, and the active Thing follow it.
- **Complete** and **reject** need no confirmation when the person asked for them. Reject means "not now": Things does not pick the Thing again for 15 minutes.
- **Reject with a reason:** when the person says why, pass it to `reject` like the app's rejection page: `--need <need>` (it needs something they lack now; the Need becomes unmet), `--depends-on <thing>`, `--duration-min`/`--duration-max`, `--start` or `--schedule`, the frequency options ("too often": a repeating frequency counts the Thing as done now, and it comes back after its wait), or `--importance <level>` (it also raises their minimum importance).
- **Delete** (`reject --delete`): confirm with the person first. `things restore` brings it back.
- **Dashboard:** if the person's setup names a snapshot file, run `things snapshot --out <that file> --tz <zone> --json` after each write. `--out -` prints the snapshot on stdout instead of a file.

## A chain of steps

For a long matter with steps in order, make one Thing per step:

1. Add the first step: `things add --group <group id> --name <step 1> --json`. Read `groupId` and `id` of the `thing` in the result.
2. Add each next step with `--depends-on <groupId/thingId of the step before>`. Repeat `--depends-on` when a step waits for more than one.
3. Things then proposes only a step whose earlier steps are done. Completing a step unblocks the next one. Do not propose a blocked step yourself.

Use `--depends-on-fully` instead when the earlier step must have no repetition left. `things edit <thing> --depends-on <thing>`, `--remove-dependency <thing>` and `--dependency-rule <thing>=fully-finished` (or `temporarily-finished`) change the order later. The `dependencies` of a Thing in a result say which steps it waits for and whether each one is `completed`.

## Links

Each Thing and each group in a result has a `url` that opens it in the web app. Give the person that link when they want to see or change something that the program cannot do.

## Updates

- You may run `things update --check --json` and tell the person when `updateAvailable` is true.
- **Ask the person before you run `things update`.** It replaces the program. Pass the same `--config-dir` as on every call: then the update also rewrites this skill, and the result lists the skill folders that it rewrote.
- On `release_not_found`, `install_dir_not_writable` or `dev_build`, tell the person the message. They update in a terminal (see "Update" in the program's README).

## Login

- **Never ask for the password in a chat, and never type it.** Tell the person to run `things login --instance <the web address of their Things site>` in a terminal on this computer. The program asks for their email and password there. `--instance` is the address that they open in the browser, for example `https://things.example.com`.
- When you use `--config-dir`, give the person the same option in the login command. Write the folder in full: an environment variable such as `$EVA_HOME` exists only in your own processes, not in the person's terminal.
- On `not_logged_in`, read `configDir` in the error. It is the folder that the program read. If you have your own folder and `configDir` is another folder, run the same command again once with `--config-dir`. If that command also fails with `not_logged_in`, or if `configDir` is your own folder, ask the person to run `things login` (see above) and stop.
- On `session_expired`, tell the person and stop. Do not retry.

## Errors

| Code | What to do |
|---|---|
| `not_logged_in` | Read `configDir` in the error. If you have your own folder and `configDir` is another folder, run the command again once with `--config-dir`. Otherwise, or if it fails again, ask the person to run `things login` (see "Login"). Stop. |
| `session_expired` | Ask the person to run `things login` (see "Login"). Stop. |
| `thing_not_found`, `group_not_found` | Run `things list --json` or `things groups --json` to find the right id. |
| `thing_ambiguous`, `group_ambiguous` | Use `groupId/thingId`, or the group id, from the message. |
| `invalid_thing` | Tell the person what is missing (a name). |
| `thing_not_deleted` | Only a deleted Thing can be erased. Ask whether to delete it first with `reject --delete`. |
| `dependency_cycle`, `dependency_incompatible`, `dependency_not_found`, `need_ambiguous`, `completion_not_found` | The dependencies or Needs you passed are not possible, not there, or not unique (for `need_ambiguous`, use the id from the message). Read the message, fix the command, and try once more. |
| `user_not_found` | Ask the person to open the app and log in once. |
| `concurrent_change` | Someone changed the same data at the same time, and nothing was written. Run the same command again once. If it fails again, tell the person. `group delete` can stop halfway: its message then says so, and the same command finishes the job. |
| `not_found`, `already_exists` | Nothing was written. Run `things list --json` to get the current ids, then try once more. |
| `too_many_writes` | The change is too large for the program. Ask the person to do it in the app. |
| `permission_denied` | The person cannot change that group. Tell them. |
| `confirmation_required` | Show the message to the person and ask. Run the same command with `--yes` only if they agree (see "Ask before a change that loses data"). |
| `email_not_verified` | Ask the person to verify their email from the app, then run `things login` again. |
| `not_allowed` | That person must allow the person you help first (see "Groups and projects"). Tell them. |
| `too_many_members` | Add at most 5 people per command. |
| `group_has_members` | Other people are in the group. Offer `things group leave` instead. |
| `last_member` | The person is the only member. Offer `things group delete` instead. |
| `invalid_email`, `member_not_found`, `need_not_found` | Check the value. Run `things group members` or `things group needs` for the right one. |
| `network` | Tell the person that Things cannot be reached now. |
| `release_not_found`, `download_failed`, `checksum_mismatch`, `install_dir_not_writable`, `dev_build`, `unsupported_platform` | `things update` changed nothing. Tell the person the message. |
| `time_zone_required` | Pass `--tz` with the person's current IANA zone, for example `--tz Europe/Madrid`. When you do not know the zone, ask the person. Never guess it. |
| `time_zone_unknown` | Use an IANA name such as `Europe/Madrid`, or an offset such as `+01:00`. |
| `local_time_invalid` | The time does not exist, or happens twice, on a day when the clocks change. Ask the person which time they mean, or add the offset that the message gives. |
| `usage` | Fix the command. Read `things <command> --help`. |
| any other code | Tell the person the message. Do not retry a write. |
