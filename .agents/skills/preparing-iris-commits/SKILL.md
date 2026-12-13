---
name: preparing-iris-commits
description: "Load this skill before drafting a commit or merge title, committing, preparing a branch for publication or merging. Skip read-only history checks."
---

# Iris website commits

Make each commit one atomic change. Write a short, imperative, sentence-case subject describing what readers or contributors see: `Drop the documentation page footer`.

Before publishing a branch, order commits so a reviewer can follow them. Before merging, run `iris format` and squash formatting changes into the commits they belong to.

For merge commits, use `[category] Description`, for example `[docs] Move documentation pages into a left rail and sections to the right`. Choose one area, never a change type such as `fix` or `feat`. Check recent merges on `main` when unsure.

- `landing` for the landing page
- `docs` for documentation pages
- `playground` for the playground
- `dev` for the development server and tooling
- `agents` for agent configuration
- `meta` for repository-wide maintenance
- `ci` for workflows
