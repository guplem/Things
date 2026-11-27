# Contributing

Thank you for your help. This page links to the rules; it does not repeat them.

## Set up

Follow "Setup" and "Git hooks" in [things/README.md](things/README.md#contributing). To test with your own data, deploy your own instance: see "Deploy your own instance" in the [root README](README.md#deploy-your-own-instance). For the command-line program, see [packages/things_cli/README.md](packages/things_cli/README.md).

## Make a change

- **Read [AGENTS.md](AGENTS.md) first.** It holds the conventions for people and AI agents: the rules, the commands, and the writing style.
- **Write the test first.** New logic starts with a failing test (red), then the code that makes it pass (green). See "Test-Driven Development" in `AGENTS.md`.
- **Use conventional commits:** `feat:`, `fix:`, `refactor:`, `chore:`, `docs:`, `test:`.
- **Work on a branch** and open a pull request to `main`. Link the issue with `Closes #<number>`.

## Checks that must pass

CI runs codegen, localizations, the format check, `flutter analyze`, and `flutter test` for the app, and `packages/check.sh` for the packages. The commands are in the "Commands" table of `AGENTS.md`. A pull request cannot merge until the `analyze-and-test` check is green.

## Review and merge

- The owner reviews every pull request. AI output carries the `waiting-for-human-check` label until a person checks it.
- Only the owner merges. A merge to `main` deploys to production, so never push to `main`.

## Security problems

Do not open a public issue. Follow [SECURITY.md](SECURITY.md).
