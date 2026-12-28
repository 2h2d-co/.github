# 2h2d-co GitHub configuration

This repository stores shared GitHub configuration for the `2h2d-co`
organization.

## Checks

Run `mise run init` after cloning.

- `mise run check` runs the shared repository checks and validates the ruleset
  files offline. Every file must be a formatted organization ruleset with a
  unique name, and this README must list it. CI runs the same checks.
- `mise run rulesets:diff` compares the files with the live organization
  rulesets and fails on any difference. It only reads from GitHub. It needs a
  `gh` login that can read organization rulesets, so CI does not run it.

## Organization rulesets

Import the JSON files in [`rulesets`](rulesets) from:

**Organization settings → Repository → Rulesets → New ruleset → Import a
ruleset**

Review each imported ruleset before saving it. The files use active enforcement,
so an imported ruleset takes effect when it is saved.

The files follow GitHub’s
[organization-ruleset import format](https://github.com/github/ruleset-recipes)
and the [organization ruleset REST schema](https://docs.github.com/rest/orgs/rules).

### Default branch deletion ruleset

[`rulesets/default-branch-prevent-deletion.json`](rulesets/default-branch-prevent-deletion.json)
targets the default branch of every organization repository and prevents branch
deletion.

The ruleset has no bypass actors.

### Default branch force-push ruleset

[`rulesets/default-branch-prevent-force-push.json`](rulesets/default-branch-prevent-force-push.json)
targets the default branch of every organization repository and prevents force
pushes.

The ruleset has no bypass actors.

### Default branch linear-history ruleset

[`rulesets/default-branch-linear-history.json`](rulesets/default-branch-linear-history.json)
targets the default branch of every organization repository and requires linear
history.

The ruleset has no bypass actors.

### Default branch pull request ruleset

[`rulesets/default-branch-pull-requests.json`](rulesets/default-branch-pull-requests.json)
targets the default branch of every organization repository. It:

- requires pull requests with one approval;
- dismisses stale approvals after new pushes;
- prevents non-exempt actors from dismissing pull request reviews;
- requires code-owner review where applicable;
- requires all review threads to be resolved;
- requires an extra approval for unattributed Copilot pull requests; and
- permits squash merges.

Organization administrators are exempt so the owner can push directly to a
default branch when necessary.

### Default branch signed commits ruleset

[`rulesets/signed-commits.json`](rulesets/signed-commits.json) targets the
default branch of every organization repository and requires verified commit
signatures.

The ruleset has no bypass actors.

### Conventional commits ruleset

[`rulesets/conventional-commits.json`](rulesets/conventional-commits.json)
targets every branch in every organization repository and requires Conventional
Commit subjects using the organization’s approved commit types.

Dependabot, organization administrators, and GitHub Actions are subject to the
commit-message requirement. Each repository configures Dependabot with
ecosystem-appropriate Conventional Commit prefixes.

## Proposed rulesets

The tag and push rulesets below are retained for later review. They are not
currently active organization rulesets.

### Proposed tag ruleset

[`rulesets/release-tag-protections.json`](rulesets/release-tag-protections.json)
targets every tag in every organization repository. It:

- requires `v`-prefixed Semantic Versioning names; and
- prevents tags from being updated or deleted.

The tag ruleset has no bypass actors so published tag references remain
immutable.

### Proposed push ruleset

[`rulesets/private-repository-push-protections.json`](rulesets/private-repository-push-protections.json)
targets every organization repository. GitHub Team applies push rulesets only to
private repositories and their fork networks. It:

- restricts changes to Actions workflows, local actions, Dependabot
  configuration, and CODEOWNERS files to bypass actors;
- limits individual files to 10 MB, excluding Git LFS objects; and
- limits file paths to 255 characters.

Organization administrators and Dependabot have an `always` bypass.

GitHub Actions and deployment-environment policies are not organization
rulesets. They must be managed through their respective GitHub settings or APIs.
