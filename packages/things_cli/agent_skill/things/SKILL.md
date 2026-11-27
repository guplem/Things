---
name: things
description: Use the person's Things through the `things` command-line program. A Thing is anything to do (a task, a habit, a reminder, an idea, or something to enjoy some day, such as a game or a film). Use this skill when the person asks what to do now or next, wants to see, add, complete or reject a Thing, or mentions their Things, their groups, or their task app.
---

# Things

## What Things is

- A **Thing** is something to do. It can be a task, a habit, a reminder, an idea, or something to enjoy some day (a game, a film, a trip). Never call every Thing a "task".
- A **group** holds Things, for example "Home" or "Work". A person can share a group with other people.
- Things chooses the next Thing with its own algorithm. The algorithm uses importance, deadlines, schedules, repetitions, dependencies and the person's settings. **Ask Things with `things next`. Never rank Things by your own judgement.**

## How to call the program

- Run `things <command> --json` every time, and read the JSON that it prints. Never parse the text output.
- An error goes to stderr as `{"error": {"code": "...", "message": "..."}}`, with a non-zero exit code. The section "Errors" says what to do for each code.
- `things <command> --help` holds the full reference of each command. Read it when you need an option that this skill does not name.
- **One login per assistant.** When your host gives you your own home folder, pass `--config-dir <your home>/things` on every call. Eva: pass `--config-dir "$EVA_HOME/things"`. Two assistants on one computer must not share a login.

## Which command to use

| The person wants to | Run |
|---|---|
| know what to do now | `things next --json` |
| see their Things | `things list --json`, with `--group <id or name>` and `--state <state>` |
| see one Thing in full | `things show <groupId/thingId> --json` |
| know their active Thing (the one that the app shows now) | `things active --json` |
| see their groups | `things groups --json` |
| add a Thing | `things add --group <id or name> --name <text> --json` |
| change a Thing | `things edit <groupId/thingId> --description <text> --json` (any field of `add`) |
| move a Thing to another group | `things move <groupId/thingId> --to <id or name> --json` |
| mark a Thing as done | `things complete <groupId/thingId> --json` |
| say "not now" to a Thing | `things reject <groupId/thingId> --json` |
| delete a Thing | `things reject <groupId/thingId> --delete --json` |

- States for `--state`: `ready`, `blocked`, `not-started`, `ongoing`, `temporarily-finished`, `fully-finished`, `deleted`, `all`. Without `--state`, `list` shows every Thing that is not deleted.
- Refer to a Thing as `groupId/thingId`. Take both ids from an earlier result.

## "What should I do now?"

1. Run `things next --json`.
2. If you know how much free time the person has (for example from their calendar), pass `--minutes <n>`. Otherwise Things uses the time left in the session that the person started in the app.
3. If the person's own rules limit which groups count (for example "only my active projects"), pass `--groups <a,b>` or `--exclude-groups <a,b>`. These options apply to this call only.
4. Show the Thing with its name, group and `url`.
5. Run `things next --set-active --json` only after the person accepts the Thing. It makes the Thing their active Thing in the app.

When `thing` is null, read `reason`: `noAvailableTime` means that the session has no time left (ask how much time they have, then pass `--minutes`). `nothingAvailable` means that nothing fits now; give `nextAvailableAt` when it is not null.

## Writing

- **Add:** choose the group from the person's own rules about what goes where. When no rule fits, ask. Set `--importance` with a level name: `negligible`, `desirable`, `mandatory` (the default) or `critical`. Optional: `--description`, `--duration-min` and `--duration-max` in minutes, `--start` and `--finish` dates.
- **Edit:** pass only the fields that change; the others stay. To remove a value, pass `--clear` with one or more of: `description`, `start`, `finish`. Keep a long-running Thing up to date this way: write the current step in `--description`, and move `--start` while the matter waits for someone.
- **Move:** confirm with the person first. The Thing gets a new id: use the `thing` of the result from then on. Its Needs, the Things that depend on it, and the active Thing follow it.
- **Complete** and **reject** need no confirmation when the person asked for them. Reject means "not now": Things does not pick the Thing again for 15 minutes.
- **Delete** (`reject --delete`): confirm with the person first. The app can restore a deleted Thing.
- **Dashboard:** if the person's setup names a snapshot file, run `things snapshot --out <that file> --json` after each write.

## Links

Each Thing and each group in a result has a `url` that opens it in the web app. Give the person that link when they want to see or change something that the program cannot do.

## Login

- **Never ask for the password in a chat, and never type it.** Tell the person to run `things login --instance <the web address of their Things site>` in a terminal on this computer. The program asks for their email and password there. `--instance` is the address that they open in the browser, for example `https://things.example.com`.
- When you use `--config-dir`, give the person the same option in the login command. Write the folder in full: an environment variable such as `$EVA_HOME` exists only in your own processes, not in the person's terminal.
- On `not_logged_in` or `session_expired`, tell the person and stop. Do not retry.

## Errors

| Code | What to do |
|---|---|
| `not_logged_in`, `session_expired` | Ask the person to run `things login` (see "Login"). Stop. |
| `thing_not_found`, `group_not_found` | Run `things list --json` or `things groups --json` to find the right id. |
| `thing_ambiguous`, `group_ambiguous` | Use `groupId/thingId`, or the group id, from the message. |
| `invalid_thing` | Tell the person what is missing (a name, or a valid dependency). |
| `user_not_found` | Ask the person to open the app and log in once. |
| `concurrent_change` | Someone changed the same data at the same time, and nothing was written. Run the same command again once. If it fails again, tell the person. |
| `not_found`, `already_exists` | Nothing was written. Run `things list --json` to get the current ids, then try once more. |
| `too_many_writes` | The change is too large for the program. Ask the person to do it in the app. |
| `permission_denied` | The person cannot change that group. Tell them. |
| `network` | Tell the person that Things cannot be reached now. |
| `usage` | Fix the command. Read `things <command> --help`. |
| any other code | Tell the person the message. Do not retry a write. |
