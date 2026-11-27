# Security policy

**Report a security problem in private, never in a public issue.** Every Things instance runs the same code and the same Firestore security rules, so a public report puts every instance at risk until a fix ships.

## How to report

Use GitHub's private vulnerability reporting: open the **Security and quality** tab of this repository (or go straight to [the report form](https://github.com/guplem/Things/security/advisories/new)) and click **Report a vulnerability**. Only you and the maintainers can see the report. GitHub explains the steps in [Privately reporting a security vulnerability](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability).

## What to include

- What an attacker can do, for example read another person's Things or change a group they are not a member of.
- The steps to reproduce it, on your own instance or with the local code.
- The files that are involved, if you know them (for example `things/firestore.rules` or a file in `packages/things_cli/`).
- The commit or the release (`cli-v<version>`) that you tested.

Do not test on an instance that you do not own, and do not read or change other people's data.

## What to expect

Things is a personal project that one person maintains in their free time. It comes with no warranty, as the [licence](LICENSE) says. The maintainer reads reports when they can, and promises no answer time and no fix. A confirmed problem usually gets a fix on `main`. Owners of other instances must update their fork to get it.

## Supported versions

A fix, when there is one, goes only to the newest code on `main` and the newest `things` command-line release.
