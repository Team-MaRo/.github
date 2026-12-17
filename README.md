# .github

My personal .github

[![License](https://img.shields.io/github/license/Team-MaRo/.github?label=License)](LICENSE.txt)
[![Contributor Covenant](https://img.shields.io/badge/Contributor%20Covenant-2.0-4baaaa)](CODE_OF_CONDUCT.md)

## Getting Started

All my community docs as fallback for all my projects that don't have one.

## Rulesets

Rulesets for a whole organization need a paid plan, so each public repository has its own. [`rulesets/`](rulesets) holds them once: one JSON file per ruleset, and [`repos.json`](rulesets/repos.json) says which repository gets which.

| File | Branch | Rules | Who can bypass |
| --- | --- | --- | --- |
| `not-deletable` | `master`, `develop` | no deletion | nobody |
| `develop` | `develop` | pull request with one approval by a code owner, no force-push, code scanning, code quality | maintainers, `@Team-MaRo/CI` |
| `master` | `master` | pull request without approval, no force-push, code scanning, code quality | nobody |
| `tests` | `master`, `develop` | the jobs listed as `checks` in `repos.json` must pass | maintainers, `@Team-MaRo/CI` |
| `only-master*` | `master`, in a repository without `develop` | like `develop` and `not-deletable` | like `develop` and `not-deletable` |

`master` does not ask for a code owner: nobody can approve their own pull request, so a release would be stuck as soon as it changes a file that `@Team-MaRo/CI` owns too.

```bash
rulesets/rulesets.sh diff                  # compare every repository, changes nothing
rulesets/rulesets.sh apply <repository>    # write the differences
```

`checks` holds the job names exactly as a pull request shows them. Change them together with the workflow: a name that no longer exists blocks every pull request, and a new job is not required until it is listed. Without `checks`, Dependabot's updates merge before the tests have finished.

It needs the [GitHub CLI](https://cli.github.com/), `jq` and admin access to the repositories. A ruleset that is not in `repos.json` is reported, never deleted.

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
