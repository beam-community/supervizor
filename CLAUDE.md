# Supervizor

A workspace for working across every repo listed in `repos.conf` at once (currently the
`beam-community`, `ueberauth` and `slime-lang` orgs). Each repo is its own git repository under
`repos/<org>/<name>`. This repo holds the tooling, shared context and skills, never their code.

## Getting the repos

`repos/` is gitignored, and every new checkout or workspace starts with it empty. If
`repos/` is empty or a repo you need is missing, run `bin/sync` (or `bin/sync <name>...`,
`bin/sync -t <tag>`) before anything else.

- `repos.conf` is the manifest: every repo, its default branch, and its tags. Read it to answer
  "which repos…" questions, and use tags (`elixir`, `lib`, `common-config`, `guardian`,
  `ueberauth`, `slime`, …) to select groups.
- `bin/sync` keeps one bare clone per repo in a shared cache and gives this checkout its own
  git worktree of each. Worktrees start **detached at `origin/<default-branch>`**. Create a
  branch before committing (`git -C repos/<org>/<name> switch -c <branch>`).
- `bin/each [filters] -- <cmd>` runs a command in each selected repo (`-j N` parallel, `-q` failures only).
- `bin/status` lists repos on a branch, with local changes, or out of date (`--prs` adds open PRs).
- `bin/discover` compares the manifest with GitHub (new, archived or renamed repos).

Branches are shared across sessions through the cache. Name branches so they won't collide
with another session's (e.g. include a topic slug), and never assume `main` exists: Slime and
most Ueberauth repos use `master`. Take the base branch from `repos.conf`.

## Working in a repo

- Each repo's own `CLAUDE.md`/`AGENTS.md` (and `.agents/PROJECT.md`) is the authority inside it.
  Read it before changing that repo.
- Run git, mix and gh from the repo's directory (`git -C repos/...`, `bin/each`), not from the
  supervizor root: the root is a different repository.
- Repos tagged `common-config` receive CI workflows, `.credo.exs`, `.formatter.exs`,
  `.tool-versions`, `AGENTS.md`/`CLAUDE.md` and agent skills from
  `beam-community/common-config`. Files that start with
  `This file is synced with beam-community/common-config` must not be edited downstream;
  change `repos/beam-community/common-config/templates/` instead. See `context/common-config.md`.
- Commits and PR titles follow Conventional Commits; Release Please owns `CHANGELOG.md` and
  the `mix.exs` version in repos that use it.

## Changes across many repos

Use the `cross-repo-change` skill. Opening PRs, pushing branches and commenting on GitHub
are visible to the community: show the target list and the change, and get the user's go-ahead
before pushing to more than one repo.

## Context

`context/` holds knowledge that spans repos and isn't in any one of them:

- `context/orgs.md`: the orgs, how they differ, and their tooling status.
- `context/common-config.md`: how shared config reaches repos and how to change it.

Keep it short and point to source files rather than copying them. Add to it when you learn
something that would have saved time on a cross-repo task.
