#!/usr/bin/env bash
# Push main of the three repositories in the right order: the privacy check first, then the submodules, then the
# parent (which records their commits).
# Run from anywhere:  bash push-on-main.sh
# It stops at the first failure: if the check finds a repository public (or you are offline), nothing is pushed.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
cd "$root"

bash scripts/check-private-repos.sh &&
  git -C memofun-api push origin main &&
  git -C memofun-front push origin main &&
  git push
