# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## Repository purpose

This is Team-MaRo's [special `.github` repository](https://docs.github.com/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file). GitHub uses files here as **org-wide defaults** for any of the owner's repos that don't define their own. There is no application code, no build, no tests, no lint — just community-health docs and reusable workflow/config files.

Edits propagate implicitly: changing `CODE_OF_CONDUCT.md` here changes the displayed CoC for every Team-MaRo repo lacking its own copy. Treat changes as cross-repo policy edits.

## Layout

Two distinct surfaces — do not confuse them:

- **Repo root** (`README.md`, `LICENSE.txt`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `SECURITY.md`, `SUPPORT.md`, `FEATURE_OR_BUG.md`, `.editorconfig`) — community-health docs, served as defaults to other repos.
- **`.github/` subdirectory** — config/automation for *this* repo only (does NOT propagate as defaults):
  - `CODEOWNERS` — `@D3strukt0r` default; the files Dependabot updates are owned by `@Team-MaRo/CI` alone, so the bot's auto-approval satisfies the code-owner requirement and no person is asked; an update that waits for a person asks the `*` owner (`dependabot-automerge.yml`).
  - `dependabot.yml` — github-actions ecosystem, grouped (all updates into one PR), weekly Monday schedule
  - `labeler.yml` — rules for `actions/labeler`
  - `ISSUE_TEMPLATE/` — bug + feature forms, `config.yml` disables blank issues
  - `PULL_REQUEST_TEMPLATE/default.md` — currently empty
  - `workflows/` — see below

## Workflows

The workflows here are shared: every repository of the organization calls them with `workflow_call`, see "Shared workflows" in `README.md`. Where they also have triggers of their own, those are for this repository. **A change reaches every repository at once**: never put a repository's name into them, and never check out or run a pull request's code in `label.yml`, which runs on `pull_request_target`. A new permission or secret has to be added to the small file in every repository too.

`keepalive.yml` runs only here: it switches scheduled workflows back on that GitHub switched off for inactivity, in every repository, and keeps this repository active with an empty commit after 50 quiet days.

## Rulesets

`rulesets/` holds the branch and tag rulesets of every public repository in the organization, see "Rulesets" in `README.md`. Change the JSON there, not in a repository's settings; `rulesets.sh diff` is read-only, `apply` is the owner's to run.

`labels/` holds the labels every repository has and its script in the same way, see "Labels" in `README.md`.

`policies/` holds the organization's Actions policy and its script in the same way, see "Actions policy" in `README.md`. A workflow that uses `pull_request_target` runs only if its path is in there.

## Branching model (from CONTRIBUTING.md)

- `develop` is the integration branch for new features. `master` is release.
- Dependabot targets `develop` (per `dependabot.yml`), not `master`.
- Bug fixes branch off the oldest affected release line; features branch off `develop`.

## Conventions

- Conventional Commits (per README) — used for automated releases/changelog in consumer repos.
- SemVer for tags.
- `.editorconfig` is authoritative for whitespace/EOL.
