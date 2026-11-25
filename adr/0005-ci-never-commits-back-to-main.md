# CI never commits back to main

## Context

The `main` branch carries a repository ruleset ("Requirements for merge", under GitHub's Settings > Rules > Rulesets) that requires the `analyze-and-test` status check before any change lands, and grants no bypass (its bypass actor list is empty). That check runs only from `.github/workflows/pull-request-checks.yml`'s `pull_request` trigger, so it can never attach to a plain push. A direct push to `main` is therefore rejected by the ruleset outright, whether it comes from a person or from a GitHub Actions workflow, and regardless of the pushing token's own permissions.

Two workflows pushed directly to `main` anyway. `automatic-deployment.yml` ended every deploy by committing a bumped `version:` in `things/pubspec.yaml`. `.github/workflows/readme-index.yml` ended every push to `main` by committing a regenerated table-of-contents block into `README.md` and `things/README.md`. Both commit steps were marked `continue-on-error: true`, added so an empty commit ("nothing to commit") would not fail the job; that same flag also swallowed the ruleset's rejection of the push itself, so the job kept reporting green while the version bump and the TOC refresh silently stopped reaching `main`.

## Decision

No CI workflow commits or pushes to `main`. Where a workflow used to persist a value that way, it now derives that value at the point of use instead, or drops it where GitHub already provides an equivalent:

- **Build version:** `automatic-deployment.yml` computes `version` inline from `${{ github.run_number }}` (unique and increasing on every run of that workflow) as `<year>.<month day>.<run_number>+<run_number>`, and overwrites `things/pubspec.yaml` with it only in the runner's own checkout, right before `flutter build web`. The version committed in git is never touched by CI; it is a placeholder.
- **README table of contents:** the generated `<!-- toc -->` blocks in `README.md` and `things/README.md` are deleted, and `readme-index.yml` is deleted with them. GitHub's file view already renders an equivalent outline from a Markdown file's headings, so nothing needs to regenerate one.

`automatic-deployment.yml`'s top-level `permissions` block is `contents: read`: the workflow only checks out and reads the repository, and no longer needs `contents: write`.

A workflow may get `contents: write` only to create tags and GitHub Releases, never to commit or push a branch. Give it to the one job that needs it, and keep `contents: read` as the workflow default. A tag and a release are not a commit to `main`, so the "Requirements for merge" ruleset does not apply to them. The CLI release workflow (`cli-release.yml`, ADR 0014) is the only such workflow today. It derives its version from its own `github.run_number`, like the deploy.

**Rejected alternative:** give the deploy workflow a ruleset bypass (a GitHub App or a personal access token with elevated rights) so it could keep committing the version bump. Rejected because a bypass credential (a guarded secret, or an app installed into that fork's own GitHub account) has to be created and stored per fork, which reintroduces exactly the per-instance setup that `adr/0003-instance-specific-values-in-appconfig.md` and `adr/0004-fork-portable-deployment-pipeline.md` removed from the rest of the deploy pipeline.

## Consequences

**Positive:**

- A green workflow run now means what it says. Previously a green run could still hide a rejected push; `continue-on-error: true` no longer needs to cover for that.
- Forks need no bypass credential or elevated token: the default `GITHUB_TOKEN` with `contents: read` is enough to deploy.

**Trade-offs and follow-up:**

- The run-number scheme makes `pubspec.yaml`'s patch segment and its build-metadata segment the same number (e.g. `2026.0101.42+42`). This is cosmetic: only the version's uniqueness matters, since it drives the versioned-directory cache busting in `things/deploy/post-process.sh`, not the two segments varying independently.
- Any future workflow that needs to persist generated content (another index, a changelog, generated docs) must publish it through a pull request or an external artifact, never a direct push to `main`; the "Requirements for merge" ruleset will silently reject a direct push exactly as it did the version bump and the TOC refresh.
