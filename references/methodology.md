# Methodology: detailed workflow

This file expands the 14 phases summarized in `SKILL.md`. Each phase lists the question, procedure,
evidence, and output. Iterate between phases as new evidence appears.

## Phase 0 — Scope, authorization, rules of engagement

**Question:** What am I allowed to test, and what counts as a valid finding?

Procedure:
1. Identify the official repository, docs, and bounty/program page.
2. Record: in-scope contracts (addresses, chains, versions), excluded components, known issues,
   severity definitions, proof requirements, disclosure channel, payout conditions.
3. Build the scope matrix (template: `assets/scope-matrix-template.md`).
4. Classify components: in-scope contract; frontend; off-chain service/keeper; infrastructure;
   third-party token/oracle/bridge; privileged roles/keys.
5. Define safe boundaries: local fork/testnet only; no live state-changing calls; no fund movement;
   no DoS; no third-party targeting.
6. If authorization or scope is ambiguous, stop and ask.

Output: signed-off scope matrix, known-issue list, safe-testing rules. Keep this in the audit root.

## Phase 1 — Target reconnaissance

**Question:** What is the system, what does it hold, and who can change it?

Procedure: read docs and source; map contracts, entry points, roles, tokens, oracles, bridges, proxies,
upgrade mechanisms; identify which contracts custody funds. Record verified facts separately from
assumptions. Record chain IDs, addresses, and block heights used for any live reads.

Output: concise target profile + component map. See `references/evm-architecture.md`.

## Phase 2 — Source and deployment verification

**Question:** Is the code I am reading the code that is actually running?

Procedure (see `deployed-contract-verification.md`): fetch complete git history; identify deployed
source via explorer standard-JSON (or Sourcify); normalize whitespace and compare; check proxy
implementation slots and storage layout; verify constructor/initializer; record version/commits; diff
consecutive versions; confirm previous fixes propagated to every dependent path. If source cannot be
verified, say so and use bytecode-level and behavioral analysis.

Output: verification report with explicit confidence level.

## Phase 3 — Architecture and trust-boundary mapping

**Question:** Where is value, and which component can change it?

Procedure: enumerate external entry points; draw internal and cross-contract call graph; mark every
external call, token transfer, oracle read, and privileged function; identify the critical accounting
variables and the invariants that protect them; mark which component is trusted to report what.

Output: attack-surface map with trust boundaries. Do not confuse a function list with an attack surface.

## Phase 4 — Function-by-function audit

**Question:** What does each function read, write, and assume?

For each externally accessible function, fill in the template in `attack-surface-checklist.md`:
visibility, access control, preconditions, reads, writes, external calls, arithmetic, rounding
direction, revert conditions, events, and invariants. Then examine **pairs and sequences** of functions:
- functions that update debt but not cash (or vice versa);
- functions that read pending interest differently;
- functions that value collateral with different rounding;
- functions that read engine/params at different lifecycle points;
- functions that apply different checks to the same external report;
- functions with different assumptions about zero values;
- state that can be inconsistent after partial execution;
- functions whose safety depends on another function having been called first.

Output: function inventory + interaction graph + candidate invariants.

## Phase 5 — Protocol-specific attack hypotheses

**Question:** What could break in *this* economic/technical model?

Derive hypotheses from the actual architecture, using `vulnerability-patterns.md` as a starting point.
Do not use one generic checklist for every protocol. Record each hypothesis in
`assets/hypothesis-template.md` with a distinct ID, vulnerable assumption, attacker capabilities,
required conditions, expected failure, impact, source locations, validation method, and duplicate status.

## Phase 6 — Independent external research

**Question:** What has broken in comparable systems, and does the target share that assumption?

Use authoritative sources (postmortems, audit reports, docs, EIPs). For each relevant incident record
root cause, exploitation conditions, impact, affected pattern, whether the target contains it, and the
evidence supporting or rejecting the comparison. External research generates testable hypotheses —
not conclusions. See `external-research.md`.

## Phase 7 — Hypothesis prioritization

Score each hypothesis (1–5) on: potential impact, exploitability, reachability, attacker cost,
supporting evidence, likelihood of being in scope, and novelty vs known issues. Prioritize high
impact + high reachability + low cost + strong evidence. Drop mere variations of one root cause.
Record why each hypothesis was kept or dropped.

## Phase 8 — Independent models

**Question:** Does the implementation match the documented intent?

Where money, shares, collateral, interest, liquidation, fees, or oracle aggregation is involved,
build a reference model independently from the documented specification — not by copying Solidity.
Implement it in a test (or a script) and use differential testing against the contract across
boundaries, extremes, and random inputs. Investigate every divergence. See `economic-security.md`
and `fuzzing-and-invariants.md`.

## Phase 9 — Testing and reproduction

Layered strategy (see `foundry-testing.md`, `fuzzing-and-invariants.md`):

- **Unit:** individual functions, normal and exceptional cases.
- **Boundary:** zero, min/max, just below/above thresholds, integer division, decimals, overflow.
- **Fuzz:** broad meaningful inputs with `bound` (not `vm.assume`), including extreme combinations.
- **Invariant:** protocol properties that must always hold; handlers + ghost variables + multiple actors.
- **Stateful:** realistic transaction sequences (deposit, borrow, repay, withdraw, liquidate, config).
- **Differential:** implementation vs independent model or reference implementation.
- **Integration:** real contract components, not only simplified mocks.
- **Fork:** pinned block, record chain/block/address/config and RPC limitations.

A large number of tests repeating one assumption is not strong evidence. Track which assumptions each
test challenges and which hypotheses each test can falsify.

## Phase 10 — Economic exploit validation

Answer all 12 questions in `SKILL.md` Phase 10 explicitly. Compute attacker cost/benefit and victim
loss. A suspicious value, price divergence, large theoretical size, or unusual model output is **not**
a vulnerability until the complete path and impact are shown. Distinguish reachability (can an
ordinary user create the state?) from profitability (would a rational attacker execute?).

## Phase 11 — PoC development

Build a minimal Foundry PoC per `poc-development.md`. It must reproduce the vulnerable path with
realistic preconditions, demonstrate the broken invariant or unauthorized effect, and include run
instructions. Mocks are allowed but must be labeled and justified. A PoC that only shows a theoretical
condition is incomplete.

## Phase 12 — False-positive elimination

Independently challenge the candidate (see `false-positive-elimination.md`): intentional behavior,
known issue, duplicate, fixed in deployed version, reachable function, attacker privilege actually
available, realistic configuration, other contract prevents it, revert before impact, harness/mock
artifact, in-scope component, real reproducible loss. Use a second analysis path or subagent where
possible. Be willing to reject your own finding.

## Phase 13 — Reporting

Use `vulnerability-reporting.md` and `assets/vulnerability-report-template.md`. Use the program's
severity definitions; do not exaggerate. Include root cause, preconditions, attacker capabilities,
step-by-step scenario, impact, PoC, evidence, remediation, and duplicate analysis.

## Phase 14 — Final outcome

Every hypothesis gets a final status: confirmed, plausible-but-unproven, rejected, duplicate,
out-of-scope, or unresolved-for-missing-evidence. The final report separates what was tested, not
tested, proven, and uncertain, plus limitations. A negative result is valid.

## Stopping conditions

Stop (or switch targets/hypotheses) when any of these hold:

- The engagement closes or the program is withdrawn.
- The relevant component is out of scope or requires a privileged key.
- Evidence cannot establish exploitability after reasonable effort.
- Further testing repeats already-falsified hypotheses without a new question.
- Remaining uncertainty is not worth additional research cost.
- A confirmed, in-scope, reproducible finding has been produced and reported.

Do not continue solely because a lot of time was invested.
