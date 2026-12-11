# Audit checklist

Use as a working checklist; copy into the engagement root and check items off with evidence.

## Phase 0 — Scope
- [ ] Scope matrix filled (template: `scope-matrix-template.md`)
- [ ] Known issues / exclusions read and recorded
- [ ] Severity and proof requirements recorded
- [ ] Safe testing boundaries defined; no live state-changing operations

## Phase 1 — Reconnaissance
- [ ] Protocol purpose and fund-holding components identified
- [ ] Contract addresses, chains, versions, verified source recorded
- [ ] Proxies, roles, tokens, oracles, bridges mapped
- [ ] Facts separated from assumptions

## Phase 2 — Source & deployment
- [ ] Full git history fetched; relevant commits identified
- [ ] Deployed source compared (whitespace-normalized) with repo
- [ ] Compiler settings / proxy implementations recorded
- [ ] Previous fixes verified in deployed source and across dependent paths
- [ ] Confidence level stated; limitations recorded

## Phase 3 — Architecture
- [ ] External function inventory complete
- [ ] Cross-contract call graph and trust boundaries drawn
- [ ] Critical accounting variables and invariants listed

## Phase 4 — Function audit
- [ ] Each function: visibility, access, preconditions, reads/writes, calls, arithmetic, rounding, reverts, invariants
- [ ] Interaction graph for functions sharing state
- [ ] Cross-function checks: debt/cash, pending interest, rounding, params, report interpretation, zero values, partial execution, call-order dependence

## Phase 5–7 — Hypotheses
- [ ] Protocol-specific hypotheses generated (not generic checklist)
- [ ] Each hypothesis has ID, assumption, attacker model, falsification condition
- [ ] External research done with URLs; comparisons recorded
- [ ] Hypotheses prioritized; duplicates/variants dropped

## Phase 8–9 — Models and testing
- [ ] Independent reference model built where money/math matters
- [ ] Differential test implemented over grid + fuzz
- [ ] Boundary tests: 0, 1, min/max, thresholds, decimals, band/chunk boundaries
- [ ] Invariant tests with handlers, ghosts, multiple actors
- [ ] Stateful sequences and integration tests
- [ ] Fork tests if possible; otherwise limitation recorded
- [ ] Gas-limit needs documented for heavy loops

## Phase 10–12 — Validation and falsification
- [ ] 12 economic questions answered for each candidate
- [ ] Attacker cost/benefit and victim loss computed
- [ ] Reachability by ordinary actions demonstrated
- [ ] PoC built, minimal and deterministic, from clean build
- [ ] False-positive checks passed; second-path/subagent challenge done
- [ ] Contract source clean (no probes), tests labeled

## Phase 13–14 — Reporting and outcome
- [ ] Report uses exact file:line, units, evidence
- [ ] Classification assigned for every hypothesis
- [ ] Final outcome separates tested / not tested / proven / uncertain
- [ ] Submitted only confirmed, in-scope, reproducible findings — or honest negative result
