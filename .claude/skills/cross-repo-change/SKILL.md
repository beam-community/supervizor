---
name: cross-repo-change
description: Make the same change across several repos in repos/ and open one PR per repo. Use for any change that targets more than one BEAM Community, Ueberauth or Slime repo, such as dependency or Elixir/OTP bumps, CI or config updates, README/license fixes, deprecation cleanups, or "do X in every guardian repo".
argument-hint: "<description of the change> [repos or tags]"
---

Apply one change to many repos, verify it in each, and open PRs only after the user approves.

## 1. Scope

- Work out the target set from the request using `repos.conf` tags and names. Ask if the scope is
  ambiguous (e.g. "all repos" when the change only makes sense for `elixir` ones).
- Run `bin/sync <targets>` so every target is present and current.
- Run `bin/status <targets>`. If a target is already on a branch or has local changes, stop and
  ask; that is someone else's work in progress.

## 2. Route through common-config first

For each file the change touches, check whether it is synced
(`bin/each <targets> -- grep -l "synced with beam-community/common-config" <path>`;
see `context/common-config.md`).

- Synced in `common-config` repos: the change belongs in
  `repos/beam-community/common-config/templates/` as **one** PR. Remove those repos from the
  fan-out and tell the user they will get the change on the next sync.
- Everything else (unsynced files, Slime and Ueberauth repos) fans out below.

## 3. Plan and confirm

Pick a branch name unique to this change, e.g. `<type>/<short-topic>` such as
`chore/bump-ex-doc-0-38`. Branches are shared with other sessions through the cache, so if
`git -C repos/<org>/<name> rev-parse --verify <branch>` already succeeds, choose another name.

Make the change in **one** representative repo first, run its checks (step 5), and show the user
the diff. Agree on the approach before repeating it everywhere: repos in these orgs vary more
than their names suggest (old Elixir versions, missing Credo or Dialyzer, umbrella layouts).

## 4. Apply

For each target, from that repo's directory:

1. Read the repo's `CLAUDE.md`/`AGENTS.md`/`.agents/PROJECT.md` if present.
2. `git switch -c <branch>` (worktrees start detached at `origin/<default-branch>`).
3. Make the change. Adapt it to the repo rather than forcing an identical diff, and note any repo
   where it does not apply, then skip that repo.
4. Commit with a Conventional Commit message (`<type>(<scope>): <description>`). Never edit
   `CHANGELOG.md`, the `mix.exs` version, or files with the common-config sync header.

With more than about five targets, run repos in parallel: one subagent per repo or small batch,
each given the agreed diff from step 3, the branch name, the repo path, and steps 4 and 5. Each
subagent should report back the result, its check output, and any deviation from the agreed diff.

## 5. Verify

In each repo, run what its CI runs. For repos on common-config that is:

```bash
mix deps.get && mix format --check-formatted && mix compile --warnings-as-errors \
  && mix credo --strict && mix test
```

For other repos, read `.github/workflows/` and run the equivalent; skip tools the repo doesn't use.
If tests need services that aren't running (Postgres, Redis), say so instead of skipping silently.
Separate failures the change caused from ones that already fail on the default branch: check the
repo's latest CI run there with `gh run list -R <org>/<name> -b <default-branch> -L 1`.

## 6. Review gate

Before anything leaves the machine, show the user a summary table:

| Repo | Branch | Commits | Checks | Notes |

plus the full diff for one repo and how the others differ from it. **Wait for an explicit go-ahead**.
Pushing and opening PRs in many community repos is public and notifies maintainers and watchers.

## 7. Open PRs

For each approved repo, using the base branch from `repos.conf` (not always `main`):

```bash
git -C repos/<org>/<name> push -u origin HEAD
gh pr create -R <org>/<name> --base <default-branch> --head <branch> \
  --title '<conventional title>' --body-file <tmpfile>
```

- Same title and body across repos, with a line linking the sibling PRs once they exist (edit the
  bodies afterwards with `gh pr edit`).
- If you lack push access, push to a fork (`gh repo fork --remote --remote-name fork`).
- Don't add labels; repos on common-config assign them from the title.
- The per-repo `pull-request` skill synced from common-config is the reference for PR body style;
  read `repos/<org>/<name>/.claude/skills/pull-request/SKILL.md` if it exists.

Finish with `bin/status --prs <targets>` and give the user the list of PR URLs and anything skipped
or failing.
