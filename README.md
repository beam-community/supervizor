# Supervizor

One place to work across every repo in the orgs listed in `repos.conf`
(currently `beam-community`, `ueberauth` and `slime-lang`), with Claude Code or by hand.

```bash
bin/sync                      # clone/update every repo into repos/<org>/<name>
bin/sync -t guardian          # only repos tagged guardian
bin/each -t elixir -j 4 -- mix test
bin/status --prs              # what's on a branch, dirty, behind, or has an open PR
bin/discover                  # repos on GitHub missing from repos.conf
```

Open Claude Code at the root of this repo: every repo is in the working directory, so there
is no need to `/add-dir`. `CLAUDE.md`, `context/` and `.claude/skills/` hold the org-wide
instructions; each repo's own `CLAUDE.md` still applies inside it.

## How checkouts work

`repos.conf` lists each repo with its default branch and tags. `bin/sync` keeps one bare
clone per repo in a shared cache (`$SUPERVIZOR_CACHE`, default `~/.cache/supervizor`) and
adds a git worktree of it under `repos/` in this checkout. Several checkouts of supervizor
(for example parallel agent workspaces) each get isolated working trees but share objects and
fetches. Worktrees start detached at `origin/<default-branch>`. `bin/sync` fast-forwards them
and never touches one that is on a branch or has local changes.

Clone URLs follow `gh config get git_protocol`; override with `SUPERVIZOR_GIT_PROTOCOL=ssh|https`.
Scripts need only git and a POSIX shell environment (bash 3.2 or later); `bin/discover` and
`--prs` need `gh`.

`repos/` is gitignored; `.ignore` re-includes it so ripgrep, and with it Claude Code's search,
still sees the repos.

## Adding a repo

Add a line to `repos.conf` (public repos only), then run `bin/sync <name>`.
