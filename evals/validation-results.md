# Validation and evaluation results

Date: 2026-12-11.

## 1. Structural validation (run)

Command: `bash scripts/validate_skill.sh`

Result: **SKILL VALID — pass=35, fail=0.**
Checks covered: SKILL.md presence; frontmatter `name`/`description` present and within spec limits;
`name` matches directory and format; all planned reference/template/script/eval files non-empty; no
20-byte addresses or hardcoded chain IDs in SKILL.md; all file links in SKILL.md resolve.

## 2. Frontmatter / YAML validation (run)

- `skills-ref` CLI: **not installed** in this environment, so the official validator was not run.
- `PyYAML` available: parsed `SKILL.md` frontmatter (`name`, `description`) and
  `agents/openai.yaml` (`interface`) successfully as mappings.
- SKILL.md body: 149 lines after frontmatter (spec recommends < 500).

## 3. Evaluation scenarios

Full autonomous agent runs of the three scenarios were **not performed** — this environment did not
provide a separate agent harness to run them end-to-end. A **static coverage check** was run instead:
each scenario's expected investigation topics were searched across `SKILL.md` and `references/`.

| Scenario | Key topics checked | Coverage |
|---|---|---|
| 01 Lending | shares (8 files), interest (7), liquidation (10), bad debt (3), third-party repayment (2), invariants (11), profit (4) | Covered conceptually. `repayFor` is a hypothetical function name; the generic "third-party repayment" pattern is in `vulnerability-patterns.md`. |
| 02 AMM | sqrtPriceX96 (2), tick (2), liquidityNet (2), callback (3), flash (1), rounding (9), token0 (2) | Covered in `oracle-and-market-data.md` and `vulnerability-patterns.md`. |
| 03 Oracle | domain separation (3), malleability (2), monotonicity (5), replay (3), freshness (3), trust-boundary variants (3) | Covered in `oracle-and-market-data.md`, `attack-surface-checklist.md`, `methodology.md`. `maxAge` is a hypothetical field name; "freshness/stale" is covered. |

Conclusion: the static check shows the skill's instructions cover the investigation steps each
scenario expects. This is **not** evidence that an agent would follow them correctly; an actual run
with a fresh agent is still required.

## 4. Known limitations / future improvement

- No `skills-ref` validation; install it and run `skills-ref validate .` when available.
- No end-to-end scenario runs; execute them with a fresh agent and capture transcripts.
- The `agents/openai.yaml` file uses only documented `interface` fields from the OpenAI skills
  convention and no tool dependencies; verify it against the target host's current schema before
  packaging as a Codex plugin.
- Tool-specific commands (Foundry flags, Slither/Echidna/Medusa/Halmos options) should be rechecked
  against installed versions; the skill says so explicitly.
- External research URLs were checked at authoring time; re-verify before relying on them.
