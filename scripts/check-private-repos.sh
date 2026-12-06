#!/usr/bin/env bash
# Check that the repositories holding copyrighted course material are NOT public on GitHub.
# Run from anywhere:  bash scripts/check-private-repos.sh      (run it before each push)
#
# It asks GitHub anonymously (no login, no token): a private repository answers 404, a public one 200.
#   memofun-api, memofun-front  must be PRIVATE (the course texts and images live in / next to them).
#   memofun (parent)            may be public, but then it must not track any course material.
# Exit code: 0 all good, 1 a problem was found, 2 GitHub could not be reached.
# It only checks and reports; it never deletes anything.
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
problems=0
unreachable=0

# Course material that must never be tracked by a repository that is public.
material='\.raw\.txt$|\.course\.yaml$|(^|/)assets/courses/|^content/it-support/|^content/comptia-a-plus/'

# repo folder | must be private (yes/no)
check() {
  local dir="$1" must_be_private="$2" name url path code
  name="$(basename "$dir")"
  url="$(git -C "$dir" remote get-url origin 2>/dev/null || true)"
  path="${url#*:}"; path="${path%.git}"            # git@host-alias:Owner/repo.git -> Owner/repo
  if [[ -z "$path" || "$path" != */* ]]; then
    echo "?  $name: cannot read the origin remote ($url)"; unreachable=1; return
  fi
  code="$(curl -s -o /dev/null -m 15 -w '%{http_code}' "https://github.com/$path" || true)"
  case "$code" in
    200)
      if [[ "$must_be_private" == yes ]]; then
        echo "✖  $name ($path) is PUBLIC but must be private: make it private NOW (GitHub > Settings > Danger Zone)."
        problems=1
      else
        echo "✔  $name ($path) is public (allowed)."
        local tracked
        tracked="$(git -C "$dir" ls-files | grep -E "$material" || true)"
        if [[ -n "$tracked" ]]; then
          echo "✖  $name is public and tracks course material:"; echo "$tracked" | sed 's/^/      /'
          problems=1
        else
          echo "   it tracks no course material."
        fi
      fi ;;
    404) echo "✔  $name ($path) is private (or not found)." ;;
    *)   echo "?  $name ($path): GitHub answered '$code', cannot tell."; unreachable=1 ;;
  esac
}

check "$root/memofun-api" yes
check "$root/memofun-front" yes
check "$root" no

if ((problems)); then
  echo; echo "A problem was found. Deleting files from a public repository does not un-publish them (history, copies):"
  echo "make the repository private first, then remove the material."
  exit 1
fi
((unreachable)) && exit 2
echo; echo "All good."
