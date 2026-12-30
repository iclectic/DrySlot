#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  '')
    # A UTC date boundary every second day keeps the cadence across months.
    (( ($(date -u +%s) / 86400) % 2 == 0 )) || exit 0
    ;;
  --manual) ;;
  *) printf 'Usage: %s [--manual]\n' "$0" >&2; exit 2 ;;
esac

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."
exec 9>"$(git rev-parse --git-path dryslot-engineering.lock)"
if ! flock -n 9; then
  printf 'A DrySlot cycle is already running.\n'
  exit 0
fi

if [[ -n $(git status --porcelain) ]]; then
  printf 'The automation checkout has local changes. Preserve or review them before retrying.\n' >&2
  exit 1
fi

command -v codex >/dev/null
command -v gh >/dev/null
timeout 2m git fetch origin refs/heads/main:refs/remotes/origin/main
git switch --no-track -c "automation/cycle-$(date -u +%Y%m%d-%H%M%S)" origin/main

timeout --kill-after=30s 90m codex --ask-for-approval never exec \
  --sandbox workspace-write \
  'Conduct one DrySlot engineering cycle. Read and follow docs/engineering/programme.md and consult the newest cycle record. Use the automation branch already created. Keep the cycle within 90 minutes and print the final report, including when blocked or when no change is justified.' 9>&-
