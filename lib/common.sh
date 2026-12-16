# Shared helpers for bin/*. Sourced, not executed. Bash 3.2 compatible (macOS default).

SUPERVIZOR_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="${SUPERVIZOR_MANIFEST:-$SUPERVIZOR_ROOT/repos.conf}"
REPOS_DIR="$SUPERVIZOR_ROOT/repos"
CACHE_DIR="${SUPERVIZOR_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/supervizor}"

die() { echo "error: $*" >&2; exit 1; }
warn() { echo "warning: $*" >&2; }

# Print manifest entries as "slug branch tags", one per line.
manifest_entries() {
  [ -f "$MANIFEST" ] || die "manifest not found: $MANIFEST"
  sed -e 's/#.*//' "$MANIFEST" | awk 'NF >= 2 { print $1, $2, (NF >= 3 ? $3 : "") }'
}

# has_tag "<tags,csv>" <tag>
has_tag() {
  case ",$1," in *",$2,"*) return 0 ;; esac
  return 1
}

# Filtering state, filled by parse_filter_args.
FILTER_TAGS=""      # space separated; entry must have all
FILTER_EXCLUDE=""   # space separated; entry must have none
FILTER_NAMES=""     # space separated; entry must match one (slug or bare name)

# Consume -t/--tag, -x/--exclude and repo names from "$@".
# Sets REST_ARGS to whatever follows "--" (for bin/each) and UNKNOWN_ARGS to unrecognized flags.
parse_filter_args() {
  REST_ARGS=()
  UNKNOWN_ARGS=()
  while [ $# -gt 0 ]; do
    case "$1" in
      -t|--tag) [ $# -ge 2 ] || die "$1 needs a value"; FILTER_TAGS="$FILTER_TAGS $(echo "$2" | tr ',' ' ')"; shift 2 ;;
      -x|--exclude) [ $# -ge 2 ] || die "$1 needs a value"; FILTER_EXCLUDE="$FILTER_EXCLUDE $(echo "$2" | tr ',' ' ')"; shift 2 ;;
      --) shift; REST_ARGS=("$@"); return 0 ;;
      -*) UNKNOWN_ARGS+=("$1"); shift ;;
      *) FILTER_NAMES="$FILTER_NAMES $1"; shift ;;
    esac
  done
}

# Print the filtered manifest entries ("slug branch tags").
selected_entries() {
  manifest_entries | while read -r slug branch tags; do
    local ok=1 t n
    for t in $FILTER_TAGS; do has_tag "$tags" "$t" || ok=0; done
    for t in $FILTER_EXCLUDE; do has_tag "$tags" "$t" && ok=0; done
    if [ -n "$FILTER_NAMES" ]; then
      local m=0
      for n in $FILTER_NAMES; do
        if [ "$n" = "$slug" ] || [ "$n" = "${slug#*/}" ]; then m=1; fi
      done
      [ $m -eq 1 ] || ok=0
    fi
    [ $ok -eq 1 ] && echo "$slug $branch $tags"
  done
  # Warn about names that matched nothing.
  local n
  for n in $FILTER_NAMES; do
    manifest_entries | awk -v n="$n" '{ s=$1; sub(/^[^\/]*\//, "", s); if ($1 == n || s == n) f=1 } END { exit !f }' \
      || warn "'$n' is not in $(basename "$MANIFEST")"
  done
}

clone_url() {
  local slug="$1" proto="${SUPERVIZOR_GIT_PROTOCOL:-}"
  if [ -z "$proto" ] && command -v gh >/dev/null 2>&1; then
    proto="$(gh config get git_protocol 2>/dev/null || true)"
  fi
  case "$proto" in
    ssh) echo "git@github.com:$slug.git" ;;
    *) echo "https://github.com/$slug.git" ;;
  esac
}
