# 2h2d-co GitHub configuration

This repository stores shared GitHub configuration for the `2h2d-co`
organization.

## Organization rulesets

Import the JSON files in [`rulesets`](rulesets) from:

**Organization settings → Repository → Rulesets → New ruleset → Import a
ruleset**

Review each imported ruleset before saving it. The files use active enforcement,
so an imported ruleset takes effect when it is saved.

The files follow GitHub’s
[organization-ruleset import format](https://github.com/github/ruleset-recipes)
and the [organization ruleset REST schema](https://docs.github.com/rest/orgs/rules).

### Default branch history ruleset

[`rulesets/default-branch-history.json`](rulesets/default-branch-history.json)
targets the default branch of every organization repository. It prevents branch
deletion and requires linear history.

Organization administrators have an `always` bypass.

### Default branch pull request ruleset

[`rulesets/default-branch-pull-requests.json`](rulesets/default-branch-pull-requests.json)
targets the default branch of every organization repository. It:

- blocks force pushes;
- requires pull requests with one approval;
- dismisses stale approvals after new pushes;
- requires code-owner review where applicable;
- requires all review threads to be resolved;
- requires an extra approval for unattributed Copilot pull requests; and
- permits squash and rebase merges.

Organization administrators are exempt so the owner can push directly to a
default branch when necessary.

### Signed commits ruleset

[`rulesets/signed-commits.json`](rulesets/signed-commits.json) targets every
branch in every organization repository and requires verified commit
signatures.

Dependabot is exempt. No other actor can bypass the rule, so maintainer and
GitHub Actions commits remain subject to signature verification.

### Conventional commits ruleset

[`rulesets/conventional-commits.json`](rulesets/conventional-commits.json)
targets every branch in every organization repository and requires Conventional
Commit subjects using the organization’s approved commit types.

Dependabot is exempt. Organization administrators and GitHub Actions remain
subject to the commit-message requirement.

### Tag ruleset

[`rulesets/release-tag-protections.json`](rulesets/release-tag-protections.json)
targets every tag in every organization repository. It:

- requires `v`-prefixed Semantic Versioning names; and
- prevents tags from being updated or deleted.

The tag ruleset has no bypass actors so published tag references remain
immutable.

### Push ruleset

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
