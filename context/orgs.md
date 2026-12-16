# Orgs

| Org | Repos | Default branch | On common-config | Notes |
|-----|-------|----------------|------------------|-------|
| `beam-community` | Libraries, GitHub Actions, sites | `main` | Most Elixir libs (tag `common-config`) | Home org; owns `common-config` and `actions-sync` |
| `ueberauth` | Ueberauth, its strategies, `oauth2`, Guardian and its extensions | `master` (except `ueberauth/ueberauth`: `main`) | No | |
| `slime-lang` | Slime, `phoenix_slime`, site, Vim syntax | `master` | No | |

Source of truth for per-repo branch and tags: `repos.conf`. Run `bin/discover` to check it
against GitHub.

## Tooling status

Slime and Ueberauth repos are not synced from `beam-community/common-config`, so they
have their own CI, lint config and release process. Before a cross-repo change, check each
target's `.github/workflows/` instead of assuming the common-config layout. Moving a repo onto common-config
means adding `.github/workflows/common-config.yaml` (see common-config's README), which also
moves it to `main`-based workflows; plan the default-branch rename alongside it.

Only public repos belong in `repos.conf`; this repo is public.
