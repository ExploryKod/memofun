#!/usr/bin/env bash
# Delete every branch on GitHub (origin) except the default one, in the parent repo and both submodules.
# Run from anywhere:  bash scripts/delete-remote-branches.sh
# It lists the branches per repo (merged into the default branch or not) and asks before deleting anything.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"

for repo in "$root" "$root/memofun-api" "$root/memofun-front"; do
  echo "== $(basename "$repo")"
  git -C "$repo" fetch --prune origin --quiet
  default="$(git -C "$repo" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null || echo origin/main)"
  default="${default#origin/}"

  branches=()
  while read -r ref; do
    name="${ref#origin/}"
    [[ "$name" == "$default" || "$name" == "HEAD" || "$ref" == "origin" ]] && continue
    branches+=("$name")
  done < <(git -C "$repo" branch -r --format='%(refname:short)')

  if ((${#branches[@]} == 0)); then
    echo "   nothing to delete (only $default)"
    continue
  fi

  for name in "${branches[@]}"; do
    if git -C "$repo" merge-base --is-ancestor "origin/$name" "origin/$default"; then
      echo "   $name (merged into $default)"
    else
      echo "   $name  ⚠ NOT merged into $default: its commits would be lost on GitHub"
    fi
  done

  read -r -p "   Delete these ${#branches[@]} branch(es) on origin? [y/N] " answer
  if [[ "$answer" == [yY] ]]; then
    git -C "$repo" push origin --delete "${branches[@]}"
  else
    echo "   skipped"
  fi
done
