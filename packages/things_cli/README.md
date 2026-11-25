# things (command-line program)

`things` lets a person or an AI assistant use their Things from a terminal. A Thing is something to do: a task, a habit, a reminder, an idea, or something to enjoy some day.

This package is the transport layer: login, configuration, and a small Firestore client. The commands today are `login`, `logout`, `whoami`, and `groups`. Commands that list, pick, add, complete, and reject Things come later.

The program is pure Dart (no Flutter). It works with any Things instance: no Firebase project is built in.

## Build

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
```

- `--instance` is the web address of a Things site on Firebase Hosting. The CLI reads the Firebase project id and web API key from `<instance>/__/firebase/init.json`. Firebase Hosting serves that address on every site ([reserved URLs](https://firebase.google.com/docs/hosting/reserved-urls)). If your site does not serve it, pass `--project-id` and `--api-key` instead. The address must use `https`, because the config that it serves decides which Firebase project receives your password. Plain `http` works only for `localhost` and `127.0.0.1` (for a local emulator). They are the values of `things/lib/global/firebase_options.dart` for the web.
- After the first login, `things login` with no instance option logs in to the same instance again.
- The account must have an email and a password. An account that uses only Google sign-in cannot log in with the CLI yet.

### Scripts and AI assistants

- Add `--json` to any command. Then stdout gets exactly one JSON document and nothing else.
- An error goes to stderr with a non-zero exit code. With `--json`, the error is `{"error": {"code": "...", "message": "..."}}`. The `code` values are stable: see `lib/src/cli_exception.dart`.
- The exit code is `64` for a wrong command line and `1` for every other error.
- To log in without a terminal, pipe the password: `printf '%s\n' "$THINGS_PASSWORD" | things login --email me@example.com --password-stdin --json`.

The CLI never takes the password as an argument, because a shell keeps the arguments in its history and other users can see them in the process list.

### Two accounts on one computer

Each configuration folder holds one login. Select a folder in this order of priority:

1. the `--config-dir <folder>` option;
2. the `THINGS_CONFIG_DIR` environment variable;
3. the platform default: `%APPDATA%\things` on Windows, `$XDG_CONFIG_HOME/things` or `~/.config/things` on Linux and macOS.

For example, give each install its own `THINGS_CONFIG_DIR`.

## Security

### What the CLI stores, and where

The CLI never stores the password. After a login, it writes `credentials.json` in the configuration folder. The file holds:

- the instance address, the Firebase project id, and the web API key (public values that every visitor of the site can read);
- your uid and email;
- the **refresh token**, a long-lived secret that gets new ID tokens;
- the last **ID token** and its expiry time. An ID token is valid for one hour. The CLI reuses it until one minute before it expires, then gets a new one with the refresh token.

The CLI writes the file atomically (to a temporary file, then a rename). On Linux and macOS, only your user can read the file (mode `600`), and a folder that the CLI creates is mode `700`. On Windows, the default `%APPDATA%` folder is private to your user account. If you choose another folder with `--config-dir` or `THINGS_CONFIG_DIR`, make sure that other users cannot read it.

Anyone who can read `credentials.json` can act as you on the instance, until you revoke the access. The CLI never prints a token, in text or in `--json` output.

### Access rules

The CLI talks to Firebase with your own ID token, like the web app. So the Firestore security rules (`things/firestore.rules`) decide what you can read and write, exactly as in the app. The CLI uses no admin key and no service account.

### Revoke access

- `things logout` deletes `credentials.json` from this computer. It does not invalidate a copy of the token that someone else took.
- To revoke every login everywhere, change your password in the app. Firebase then rejects all refresh tokens of your account, and each CLI fails with the error code `session_expired` within one hour, when its cached ID token expires.

## Develop

- Tests: `dart test`. They are pure Dart and never call the network. `CliContext` (`lib/src/cli_context.dart`) holds the HTTP client, the clock, the file system, the environment, and the terminal, and the tests replace each one with a fake (`test/support/fakes.dart`).
- All checks, like CI: `../check.sh` (format check, `dart analyze --fatal-infos`, `dart test` for every package under `packages/`).
- Lints: `analysis_options.yaml` includes the shared repository rules from `analysis_options.shared.yaml` at the repository root.
- To add a command, subclass `ThingsCommand` (`lib/src/commands/things_command.dart`), return a `CommandOutput` from `execute()`, throw a `CliException` for an error, and register the command in `lib/src/cli_runner.dart`. Use `firestore()` for an authenticated Firestore client.
