# .github

My personal .github

[![License](https://img.shields.io/github/license/Team-MaRo/.github?label=License)](LICENSE.txt)
[![Contributor Covenant](https://img.shields.io/badge/Contributor%20Covenant-2.0-4baaaa)](CODE_OF_CONDUCT.md)

## Getting Started

All my community docs as fallback for all my projects that don't have one.

## Shared workflows

[`.github/workflows/`](.github/workflows) holds the workflows that are the same in every repository. A repository only keeps a small file with the triggers, the permissions and the secrets, which calls them:

```yaml
jobs:
  label:
    uses: Team-MaRo/.github/.github/workflows/label.yml@master
```

| Workflow | What it does |
| --- | --- |
| `label.yml` | labels pull requests by the repository's `.github/labeler.yml`, from forks too |
| `stale.yml` | marks and closes what waits for its author: only with the label `awaiting-feedback` or `awaiting-answers`, which you set by hand. It goes away when the author comments |
| `dependabot-validate.yml` | checks `.github/dependabot.yml`, with the result in the job summary |
| `dependabot-automerge.yml` | approves Dependabot's minor and patch updates, and nix updates that only change `flake.lock`, and rebases them onto the target branch once the tests pass, without a merge commit. Not in private repositories, which have no branch rules. An update it does not merge asks the users on the last `*` line of the target branch's CODEOWNERS for a review |
| `dockerhub-description.yml` | copies the README to Docker Hub |
| `bump-pnpm-hash.yml` | updates `pnpmDeps.hash` in `flake.nix` after a change to `pnpm-lock.yaml` |

[`keepalive.yml`](.github/workflows/keepalive.yml) runs only here, once a day: GitHub switches a repository's scheduled workflows off after 60 days without activity, and it switches them back on in every repository of the organization, so no repository needs a keepalive commit of its own. After 50 days without a commit, it also pushes an empty commit here, or it would switch itself off.

[`actions/scripts/`](actions/scripts) puts the shared scripts on the `PATH` of a job: `uses: Team-MaRo/.github/actions/scripts@master`, then for example `summarize-step.sh "Lint" pnpm run lint`. `docker-hub-tags.sh <repository>` prints the tags of a Docker Hub repository grouped by the image they point to, as JSON, so a build can pick the upstream versions to follow, or with `--allow-missing` see which versions of its own image are already published (`[]` when the image does not exist yet); `docker-hub-tags.sh --help` lists the options. It reads Docker Hub without a login, which returns at most 1000 tags, so it cannot read repositories with more, such as the official `php` image.

`bump-pnpm-hash.sh` also works by hand, on Linux with Nix, in the root of a repository:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Team-MaRo/.github/master/actions/scripts/bump-pnpm-hash.sh)
```

For a new repository, the small files are in [`workflow-templates/`](workflow-templates): GitHub offers them there under Actions > New workflow. They are copied once, so a new trigger, permission or secret has to be added to the template and to every repository.

A change here reaches every repository with its next run. A called workflow never gets more permissions than the small file grants.

## Rulesets

Rulesets for a whole organization need a paid plan, so each public repository has its own. [`rulesets/`](rulesets) holds them once: one JSON file per ruleset, and [`repos.json`](rulesets/repos.json) says which repository gets which.

| File | Branch or tag | Rules | Who can bypass |
| --- | --- | --- | --- |
| `not-deletable` | `master`, `develop` | no deletion | nobody |
| `develop` | `develop` | pull request with one approval by a code owner, no force-push, code scanning, code quality | maintainers, `@Team-MaRo/CI` |
| `master` | `master` | pull request without approval, no force-push, code scanning, code quality | nobody |
| `tests` | `master`, `develop` | the jobs listed as `checks` in `repos.json` must pass | maintainers, `@Team-MaRo/CI` |
| `only-master*` | `master`, in a repository without `develop` | like `develop` and `not-deletable` | like `develop` and `not-deletable` |
| `tags` | every tag, in the libraries | no moving, no deletion | admins |

`master` does not ask for a code owner: nobody can approve their own pull request, so a release would be stuck as soon as it changes a file that `@Team-MaRo/CI` owns.

```bash
rulesets/rulesets.sh diff                  # compare every repository, changes nothing
rulesets/rulesets.sh apply <repository>    # write the differences
```

`tags` keeps a published version what it was: Packagist refuses a moved tag, but whoever installs straight from GitHub gets whatever the tag points to. Moving and deleting are blocked together, because a tag that can be deleted can be created again on another commit. A broken release is fixed with a new version. An admin can still delete a tag, for example after malware got into a release.

GitHub's [immutable releases](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases) would go one step further and could be enabled as well: the name of a released tag can then never be used again, not even by an admin. They are a setting of the repository or the organization ("Releases"), not a ruleset, and only cover releases published after enabling them.

`checks` holds the job names exactly as a pull request shows them. Change them together with the workflow: a name that no longer exists blocks every pull request, and a new job is not required until it is listed. Without `checks`, Dependabot's updates merge before the tests have finished.

It needs the [GitHub CLI](https://cli.github.com/), `jq` and admin access to the repositories. A ruleset that is not in `repos.json` is reported, never deleted.

## Labels

[`labels/labels.json`](labels/labels.json) holds the labels that every repository has. The script asks GitHub for the repositories, so a new one is included without adding it anywhere; archived ones and forks are left out.

```bash
labels/labels.sh diff                  # compare every repository, changes nothing
labels/labels.sh apply <repository>    # create and update, without a name everywhere
```

Run it for every new repository: Dependabot does not create the label `dependabot :robot:` from `dependabot.yml`, it complains that it is missing.

It never deletes a label: a repository can have more of its own, for example those in its `.github/labeler.yml`.

## Actions policy

GitHub blocks `pull_request_target` in public repositories unless a policy allows it. [`policies/pull-request-target.json`](policies/pull-request-target.json) allows it for two workflows. `label.yml`: with `pull_request`, a fork's pull request gets no write access and stays without labels. `publish.yml` in `homebrew-tap`: it publishes a formula's bottles once a pull request has the label `pr-pull`.

```bash
gh auth refresh -h github.com -s admin:org    # once, the policy belongs to the organization
policies/policies.sh diff                     # compare, changes nothing
policies/policies.sh apply                    # write the differences
gh auth refresh -h github.com -r admin:org    # take the right away again
```

## Contributing

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct and the process for submitting pull requests.

This project uses [Conventional Commits](https://www.conventionalcommits.org/).

## Authors

### Special thanks for all the people who had helped this project so far

- **Manuele** - [D3strukt0r](https://github.com/D3strukt0r)

See also the full list of [contributors][gh-contributors] who participated in this project.

### I would like to join this list. How can I help the project?

We're currently looking for contributions for the following:

- [ ] Bug fixes
- [ ] Translations
- [ ] etc...

For more information, please refer to our [CONTRIBUTING.md](CONTRIBUTING.md) guide.

## License

This project is licensed under the MIT License - see the [LICENSE.txt](LICENSE.txt) file for details.

## Acknowledgments

This project currently uses no third-party libraries or copied code.

[gh-contributors]: https://github.com/Team-MaRo/.github/contributors
