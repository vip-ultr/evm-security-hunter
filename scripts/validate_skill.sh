#!/usr/bin/env bash
# Validate the evm-security-hunter skill structure and SKILL.md frontmatter.
# Non-destructive: reads files only. Dependencies: bash, coreutils; python3 optional for exact checks.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NAME="$(basename "$ROOT")"
SKILL="$ROOT/SKILL.md"
fail=0
pass=0

ok()   { printf '  PASS  %s\n' "$1"; pass=$((pass+1)); }
bad()  { printf '  FAIL  %s\n' "$1"; fail=$((fail+1)); }
head1() { printf '\n== %s ==\n' "$1"; }

head1 "Skill location"
[ -f "$SKILL" ] && ok "SKILL.md exists at $SKILL" || { bad "SKILL.md missing"; echo "Cannot continue."; exit 1; }

head1 "Frontmatter"
fm="$(awk 'NR==1 && $0=="---"{on=1;next} on && $0=="---"{exit} on{print}' "$SKILL")"
fname="$(printf '%s\n' "$fm" | awk -F': *' '/^name:/{print $2; exit}' | tr -d '"'"'"'')"
fdesc="$(printf '%s\n' "$fm" | awk -F': *' '/^description:/{print $2; exit}' | tr -d '"'"'"'')"

[ -n "$fname" ] && ok "name present: $fname" || bad "name missing in frontmatter"
[ "$fname" = "$NAME" ] && ok "name matches directory ($NAME)" || bad "name '$fname' != directory '$NAME'"
[ -n "$fdesc" ] && ok "description present" || bad "description missing"
if [ -n "$fdesc" ]; then
  dlen=${#fdesc}
  [ "$dlen" -le 1024 ] && ok "description length $dlen <= 1024" || bad "description length $dlen > 1024"
fi
printf '%s\n' "$fname" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' && ok "name format valid" || bad "name must be lowercase alphanumeric + single hyphens"

head1 "Required structure"
for f in \
  "SKILL.md" \
  "agents/openai.yaml" \
  "references/methodology.md" \
  "references/evm-architecture.md" \
  "references/attack-surface-checklist.md" \
  "references/vulnerability-patterns.md" \
  "references/economic-security.md" \
  "references/oracle-and-market-data.md" \
  "references/foundry-testing.md" \
  "references/fuzzing-and-invariants.md" \
  "references/deployed-contract-verification.md" \
  "references/external-research.md" \
  "references/false-positive-elimination.md" \
  "references/poc-development.md" \
  "references/vulnerability-reporting.md" \
  "references/isobath-lessons.md" \
  "references/references-and-sources.md" \
  "assets/hypothesis-template.md" \
  "assets/audit-checklist.md" \
  "assets/vulnerability-report-template.md" \
  "assets/scope-matrix-template.md" \
  "scripts/validate_skill.sh" \
  "evals/README.md" \
  "evals/scenario-01-lending.md" \
  "evals/scenario-02-amm.md" \
  "evals/scenario-03-oracle.md"
do
  if [ -s "$ROOT/$f" ]; then ok "$f non-empty"; else bad "$f missing or empty"; fi
done

head1 "Portability / hardcoding check"
# SKILL.md body should not hardcode 20-byte addresses or chain ids
addr_hits="$(grep -Eo '0x[0-9a-fA-F]{40}' "$SKILL" | wc -l | tr -d ' ')"
[ "$addr_hits" = "0" ] && ok "no 20-byte addresses in SKILL.md" || bad "SKILL.md contains $addr_hits address-like strings"
chain_hits="$(grep -Eio 'chain id[: ]+[0-9]+' "$SKILL" | wc -l | tr -d ' ')"
[ "$chain_hits" = "0" ] && ok "no hardcoded chain id in SKILL.md" || bad "SKILL.md contains a hardcoded chain id"

head1 "Reference links resolve"
# Every references/... path mentioned in SKILL.md should exist
missing=0
for p in $(grep -Eo '(references|assets|scripts|evals)/[A-Za-z0-9._/-]+\.md' "$SKILL" | sort -u); do
  [ -f "$ROOT/$p" ] || { bad "SKILL.md references missing file: $p"; missing=$((missing+1)); }
done
[ "$missing" = "0" ] && ok "all file links in SKILL.md resolve"

head1 "Summary"
printf '  pass=%d fail=%d\n' "$pass" "$fail"
if [ "$fail" -eq 0 ]; then echo "SKILL VALID"; exit 0; else echo "SKILL INVALID"; exit 1; fi
