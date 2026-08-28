# 2h2d-co GitHub configuration

This repository stores shared GitHub configuration for the `2h2d-co`
organization.

## Organization rulesets

Import the JSON files in [`rulesets`](rulesets) from:

**Organization settings → Repository → Rulesets → New ruleset → Import a
ruleset**

Review each imported ruleset before saving it. The files use active enforcement,
so an imported ruleset takes effect when it is saved.

### Default branch protections

[`rulesets/default-branch-protections.json`](rulesets/default-branch-protections.json)
targets the default branch of every organization repository except the
permanently excluded repositories documented in the file. It:

- blocks branch deletion and force pushes;
- requires linear history;
- requires pull requests with one approval;
- dismisses stale approvals after new pushes;
- requires code-owner review where applicable; and
- requires all review threads to be resolved.

Organization administrators have an `always` bypass so the owner can push
directly to a default branch when necessary.

GitHub Actions and deployment-environment policies are not organization
rulesets. They must be managed through their respective GitHub settings or APIs.
