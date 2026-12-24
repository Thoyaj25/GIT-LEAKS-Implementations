#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf -- "$scratch"' EXIT
repo="$scratch/repo"
mkdir "$repo"
git -C "$repo" init -q
git -C "$repo" -c user.name='Scanner Lab' -c user.email='scanner@example.invalid' commit --allow-empty -qm initial
cp "$root/.gitleaks.toml" "$repo/.gitleaks.toml"

printf '%s\n' 'This file contains no credentials.' > "$repo/example.txt"
git -C "$repo" add example.txt
gitleaks git --staged --config "$repo/.gitleaks.toml" --redact=100 --no-banner --exit-code 23 "$repo"
echo 'PASS: clean staged change accepted'

# This deliberately creates a harmless synthetic marker, not a service credential.
# Compose it in the temporary directory rather than track a matching fixture.
printf 'DEMO-%s-%s\n' 'LEAK' 'EXAMPLE123456789' > "$repo/fixture.txt"
git -C "$repo" add fixture.txt
status=0
gitleaks git --staged --config "$repo/.gitleaks.toml" --redact=100 --no-banner --exit-code 23 \
  --report-format json --report-path "$scratch/findings.json" "$repo" || status=$?
if [ "$status" -ne 23 ]; then
  printf 'FAIL: expected scan finding exit 23; got %s\n' "$status" >&2
  exit 1
fi

# Never print the report or its values.
python3 - "$scratch/findings.json" <<'PY'
import json
import sys
with open(sys.argv[1], encoding="utf-8") as report:
    findings = json.load(report)
if not any(item.get("RuleID") == "demo-synthetic-secret"
           and item.get("File", "").endswith("fixture.txt")
           for item in findings):
    raise SystemExit("FAIL: expected synthetic rule and fixture path not found")
PY
echo 'PASS: synthetic staged finding blocked, expected rule confirmed'
