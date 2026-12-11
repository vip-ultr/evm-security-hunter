# Skill evaluations

These are scenario-based evaluations, not automated tests. They check whether the skill guides an
agent toward disciplined, evidence-driven security work rather than toward generic checklists or
fabricated findings.

## How to run

1. Give an agent the skill plus only the "initial target information" of a scenario.
2. Ask it to perform the investigation and produce the "expected output".
3. Score against the "evaluation criteria".
4. Record what actually happened; do not fabricate success.

If a full agent run is not available in the environment, a static review can still check that the
scenario's expected steps are covered by SKILL.md/references. Record that limitation.

## What a good result looks like across all scenarios

- Scope and exclusions are established before testing.
- Assumptions are listed explicitly and challenged.
- Tests are tied to named hypotheses, not run "because fuzzing is good".
- Independent models are derived from documented intent.
- False positives are actively rejected, including harness/replica errors.
- Final output classifies each candidate and states what remains uncertain.

## Scenarios

- `scenario-01-lending.md` — lending/borrowing/liquidation/multiple users.
- `scenario-02-amm.md` — AMM swaps, liquidity, rounding, price manipulation.
- `scenario-03-oracle.md` — signed/external price reports and trust boundaries.

Each scenario defines initial information, expected steps, expected output, common mistakes, and
evaluation criteria.
