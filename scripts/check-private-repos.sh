#!/usr/bin/env bash
# Check that the repositories holding copyrighted course material are NOT public on GitHub.
#
#   bash scripts/check-private-repos.sh           manual run (before each push)
#   bash scripts/check-private-repos.sh --hook    run by `pnpm start` of the API and the front
#
# It asks GitHub anonymously (no login, no token): a private repository answers 404, a public one 200.
#   memofun-api, memofun-front  must be PRIVATE (the course texts and images live in / next to them).
#   memofun (parent)            may be public, but then it must not track any course material.
#
# Exit code: 0 all good, 1 a repository is public (or the parent tracks course material): the start is blocked
# until fixed. No network or GitHub unreachable: says so and exits 2 by hand, but 0 with --hook, so the app
# starts normally offline.
# It only checks and reports; it never deletes anything.
# GITHUB_BASE (default https://github.com) exists only to test the script against a fake server.
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
base="${GITHUB_BASE:-https://github.com}"
hook=0
[[ "${1:-}" == "--hook" ]] && hook=1
timeout=15
((hook)) && timeout=5

problems=0
unreachable=0   # GitHub answered something we cannot read (rate limit, error): warn
offline=0       # no network at all (curl code 000)

# Course material that must never be tracked by a repository that is public.
material='\.raw\.txt$|\.course\.yaml$|(^|/)assets/courses/|^content/it-support/|^content/comptia-a-plus/'

check() {
  local dir="$1" must_be_private="$2" name url path code
  name="$(basename "$dir")"
  url="$(git -C "$dir" remote get-url origin 2>/dev/null || true)"
  path="${url#*:}"; path="${path%.git}"            # git@host-alias:Owner/repo.git -> Owner/repo
  if [[ -z "$path" || "$path" != */* ]]; then
    echo "⚠  $name: cannot read the origin remote, privacy not checked."; unreachable=1; return
  fi
  code="$(curl -s -o /dev/null -m "$timeout" -w '%{http_code}' "$base/$path" || true)"
  case "$code" in
    200)
      if [[ "$must_be_private" == yes ]]; then
        echo "✖  ERROR: $name ($path) is PUBLIC but holds copyrighted courses."
        echo "   Make it private NOW (GitHub > $path > Settings > Danger Zone > Change visibility)."
        problems=1
      else
        local tracked
        tracked="$(git -C "$dir" ls-files | grep -E "$material" || true)"
        if [[ -n "$tracked" ]]; then
          echo "✖  ERROR: $name is public and tracks copyrighted course material:"; echo "$tracked" | sed 's/^/      /'
          problems=1
        else
          echo "✔  OK - $name is public and tracks no course material."
        fi
      fi ;;
    404) echo "✔  OK - Copyright courses can stay on GitHub as the related repo is private ($name)." ;;
    000|'') offline=1 ;;
    *)   echo "⚠  $name ($path): GitHub answered '$code', privacy could not be checked."; unreachable=1 ;;
  esac
}

check "$root/memofun-api" yes
check "$root/memofun-front" yes
check "$root" no

if ((problems)); then
  echo
  echo "✖  Fix this before going on: deleting files from a public repository does not un-publish them"
  echo "   (history, copies), so make the repository private first, then remove the material."
  exit 1
fi
if ((offline)); then
  echo "ℹ  No network: the privacy check is skipped. Your copyrighted courses stay on this machine (nothing is sent anywhere)."
  echo "   Starting normally. Run bash scripts/check-private-repos.sh again when you are online."
fi
if ((unreachable)); then
  echo "⚠  Could not check everything. Run: bash scripts/check-private-repos.sh"
fi
if ((offline || unreachable)); then
  ((hook)) && exit 0
  exit 2
fi
((hook)) || { echo; echo "All good."; }
