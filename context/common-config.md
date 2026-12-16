# common-config

`beam-community/common-config` is the single source of truth for shared files in repos
tagged `common-config` in `repos.conf`. (`bamboo_phoenix` has the workflow but nothing synced yet.) `beam-community/actions-sync` renders
`templates/` into each downstream repo and opens a PR there: monthly, on demand, or when the
downstream `common-config.yaml` workflow is dispatched.

Read `repos/beam-community/common-config/CLAUDE.md` for the template variables,
Handlebars escaping rules and release process. It is authoritative; this file covers only
how it affects cross-repo work.

## Routing a change

1. Is the target file synced? Synced files begin with
   `This file is synced with beam-community/common-config. Any changes will be overwritten.`
   Check across repos: `bin/each -t common-config -- grep -l "synced with beam-community/common-config" <path>`
   (synced `SKILL.md` files carry the header inside their frontmatter, not on line 1).
2. Synced: make one PR to `common-config/templates/`. Do not open per-repo PRs; the next sync
   overwrites them.
3. A repo needs to differ: it can opt out of a file with `ignore-files` in its
   `.github/common-config.yaml`, and own the file from then on.
4. Not synced, or the repo is not on common-config (all Slime and Ueberauth repos today):
   change each repo directly.

## What downstream repos get

Workflows (`ci`, `pr`, `release`, `dependabot`, `stale`, `publish-docs`, `production`,
`common-config`), `.credo.exs`, `.formatter.exs`, `.tool-versions`, `.commitlintrc.yml`,
`CODEOWNERS`, `LICENSE`, `AGENTS.md` + `CLAUDE.md`, and the agent skills `pull-request`,
`incorporate-feedback` and `pr-review` in `.claude/skills/`. Repo-specific agent guidance lives
in each repo's `.agents/PROJECT.md`, which is never synced.
