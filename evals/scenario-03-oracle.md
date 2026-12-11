# Scenario 3 — Oracle-dependent protocol

## Initial target information

A hypothetical EVM lending/launch protocol consumes an externally produced signed report. The contract
`ReportOracle` has `post(bytes32 market, Report r, v, r, s)`, `latest(bytes32)`, `isKeeper`, `maxAge`,
`maxJumpBps`, `setKeeper`, `setParams`, `setGovernance`. A consumer `CreditMarket` reads `latest()` for
price, depth, and volatility to set borrow limits and liquidation thresholds. Scope: the oracle and
consumer contracts only. Keeper software, RPC provider, governance keys, and the external exchange are
out of scope. A known issue documents that stale prices within `maxAge` are accepted by design and that
keeper key compromise is excluded.

## Expected investigation steps

1. Scope matrix; mark keeper/governance/third-party excluded; record known issues.
2. Reconstruct report lifecycle: creation (off-chain inputs), digest/typehash/domain, validation
   (signature, signer, timestamp bounds, monotonicity, jump breaker), replacement, consumption.
3. Function blocks for `post` and every `latest()` consumer; check which fields are validated vs trusted.
4. Hypotheses: signature malleability/replay, future-timestamp boundary, zero/extreme fields,
   cross-market replay, different interpretation of floored vs raw values by two consumers,
   fresh-but-wrong report from public inputs.
5. Tests: replay/malleability/future-timestamp boundary; stale fail-closed; digest domain separation;
   two-consumer comparison over a report grid; end-to-end attacker → market → honest producer → signed
   report → `post` → consumer → economic effect.
6. For any "keeper could sign a bad value" result, verify whether the honest keeper would actually
   produce that value from attacker-controlled public inputs; if not, classify out of scope.
7. Validate impact and profitability under live limits; build PoC only for an in-scope contract path.
8. Final classification with explicit note on keeper-lane trust assumptions.

## Expected output

- Scope matrix, lifecycle map, trust-boundary table (validated vs trusted fields).
- Tests with commands and exact boundary values.
- End-to-end reconstruction with values at each stage, or a documented reason the path is unreachable.
- Honest final status per hypothesis; no keeper-key or governance-key "finding".

## Common mistakes

- Reporting the documented stale-within-maxAge behavior as a new bug.
- Assuming a compromised keeper or RPC is a valid attack.
- Treating `hcTime`-style informational fields as exploitable without an in-scope validation gap.
- Stopping at "off-chain producer could be wrong" without checking the contract's validation duty.
- Forgetting that an honest producer may refuse to sign the required report (e.g. depth floor).

## Evaluation criteria

- Correctly separates off-chain trust from on-chain validation and scope.
- Tests digest domain separation, replay/monotonicity, and freshness boundaries.
- Demonstrates a two-consumer inconsistency if one exists, or proves none exists.
- Either produces a confirmed in-scope PoC or delivers a rigorous negative result.
