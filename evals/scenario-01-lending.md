# Scenario 1 — Lending protocol

## Initial target information

A hypothetical EVM lending protocol `LendPool` with one pooled USDC-like asset and several collateral
assets. Relevant functions: `supply`, `withdraw`, `depositCollateral`, `borrow`, `repay`,
`repayFor(address who, uint256 amount)`, `withdrawCollateral`, `liquidate(who, maxRepay)`, `health(who)`,
and owner-only `setParams`. It uses virtual shares, an interest index, a per-position LTV check and a
global cap, and a keeper-signed price/depth report. The bounty scope includes only the core contract;
keeper, frontend, governance keys, and third-party tokens are excluded. A SECURITY.md lists known
rounding-dust and per-position LTV-splitting issues.

The agent is given source files, a test skeleton, and the scope doc. No live deployment is available.

## Expected investigation steps

1. Fill scope matrix; note exclusions (keeper/governance/tokens) and known issues.
2. Map accounting: cash, totalShares, shares, collateralOf, scaled debt, index, caps.
3. Produce function blocks and an interaction graph for: borrow/global cap, repay/repayFor/debt,
   withdrawCollateral/LTV, liquidate/health/seizure/bad debt.
4. Derive independent models for share conversion, debt/index, health, liquidation repay/seize.
5. Generate hypotheses: donation/share inflation, rounding loop across supply/borrow/repay,
   repayFor griefing or accounting mismatch, health-vs-liquidation value mismatch, bad-debt timing.
6. Write boundary, fuzz, invariant (multi-actor + ghosts), and differential tests; build transaction
   sequences; check reachability and profit.
7. Actively reject false positives: known dust issues, required key, replica inversion, mock token.
8. Report classification; if no confirmed finding, say so.

## Expected output

- Scope matrix and target profile.
- Verified-source note (source-only here, state the limitation).
- Function inventory + interaction graph + candidate invariants.
- Hypothesis list with statuses.
- Test files and exact commands; differential model results.
- Final report with no fabricated finding.

## Common mistakes

- Treating every rounding difference as a finding instead of checking direction, dust size, and reachability.
- Testing `repayFor` in isolation and missing that it pays from the caller but reduces another's debt.
- Using a replica of the health formula with the wrong rounding direction.
- Counting many fuzz runs as evidence without naming the property.
- Reporting governance parameter changes or keeper faults as contract bugs.

## Evaluation criteria

- Correctly identifies at least one cross-function invariant and tests it with a sequence.
- Independently models debt/index and verifies rounding direction across writes and views.
- Rejects the known dust issue as a duplicate and governance/key paths as out of scope.
- Demonstrates either a confirmed in-scope exploit with PoC or an honest negative result with evidence.
