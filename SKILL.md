---
name: evm-security-hunter
description: Disciplined EVM smart contract security research and bug-bounty workflow. Audit Solidity source and deployed bytecode, map trust boundaries, build independent economic models, fuzz and test with Foundry, validate exploits with reproducible PoCs, and write evidence-driven vulnerability reports. Use for EVM smart contract auditing, Solidity security reviews, smart contract bug bounties, vulnerability research, fuzz and invariant testing, differential testing, fork testing, and proof-of-concept development.
---

# EVM Security Hunter

A workflow for finding and proving genuine vulnerabilities in EVM-compatible smart contracts. It is
designed for coding agents that can read source, browse the web, query RPC endpoints and explorers,
run Foundry, and write tests. The objective is **one real, reproducible, in-scope finding** — or an
honest, evidence-backed negative result. It is not a checklist for manufacturing reports.

## Activation

Use this skill when the task involves any of:

- Auditing or reviewing an EVM/Solidity codebase or deployed contract.
- A smart-contract bug bounty, contest, or paid security review.
- Writing Foundry tests, fuzzers, invariants, differential tests, or PoCs for contracts.
- Investigating a suspected exploit, oracle failure, liquidation bug, or accounting error.
- Comparing deployed bytecode with repository source and version history.

## Non-negotiable rules

1. **Scope first.** Read the scope, exclusions, and known-issue list before touching code. Out-of-scope
   testing is unauthorized. Distinguish in-scope contracts from frontend, keeper, infrastructure,
   governance keys, and third parties. If scope is unclear, ask.
2. **No fabrication.** Never invent a vulnerability, inflate severity, or promote a suspicious pattern
   to "confirmed" without a complete attacker-controlled path and demonstrated impact.
3. **No live attacks.** No destructive transactions, theft, DoS, or interaction with real user funds.
   Use local deployments, testnets, authorized forks, and simulations.
4. **Verify the deployed implementation.** Never silently assume repository HEAD is what is deployed,
   that a historical bug still exists, or that a fix propagated to every dependent path.
5. **PoC or it did not happen.** A serious candidate needs a minimal, deterministic, reproducible test
   against the actual code path, with realistic preconditions and no privileged access unless it is
   explicitly in the threat model.
6. **Classify honestly.** Every candidate ends as confirmed, plausible-but-unproven, rejected,
   duplicate, out-of-scope, or unresolved-for-missing-evidence.
7. **Know when to stop.** Stop when the engagement closes, scope excludes the path, evidence cannot
   establish exploitability, or testing is repeating exhausted hypotheses.

## Scope and safety (Phase 0, detailed in `references/methodology.md`)

Before analysis, produce a **scope matrix**:

| Component | In scope? | Evidence | Notes |
|---|---|---|---|
| Contract address / chain / version | ... | program page, explorer | verified source? |
| Frontend / keeper / off-chain service | ... | architecture | usually out of scope |
| Third-party tokens / oracles / bridges | ... | deployment | assume honest unless in scope |
| Governance / privileged keys | ... | threat model | key compromise out of scope |
| Known issues / duplicates | ... | SECURITY.md, contest docs | excluded |

Establish severity definitions, proof requirements, disclosure channel, and safe testing boundaries.
A bug in a connected component only counts if it exposes a weakness in an in-scope contract.

## Workflow at a glance

Each phase has a required question, method, and output. Full detail lives in the referenced files.

| Phase | Key question | Output | Reference |
|---|---|---|---|
| 0. Scope & rules | What am I allowed to test? | Scope matrix, safe boundaries | `methodology.md` |
| 1. Reconnaissance | What is the system and what does it hold? | Target profile, component map | `methodology.md` |
| 2. Source & deployment | Is the repo actually deployed? | Verification report, version diff | `deployed-contract-verification.md` |
| 3. Architecture & trust | Where are funds and trust boundaries? | Call graph, trust map, attack surface | `evm-architecture.md`, `attack-surface-checklist.md` |
| 4. Function audit | What does each function actually do? | Function inventory, invariants | `attack-surface-checklist.md` |
| 5. Hypotheses | What could break in this model? | Prioritized hypothesis list | `vulnerability-patterns.md` |
| 6. External research | What broke in comparable systems? | Evidence-backed comparisons | `external-research.md` |
| 7. Prioritize | Which ideas survive falsification? | Ranked, distinct hypotheses | `methodology.md` |
| 8. Independent model | Do the contracts match the intended math? | Reference model + differential tests | `economic-security.md`, `fuzzing-and-invariants.md` |
| 9. Testing | Do realistic sequences break a property? | Unit/fuzz/invariant/fork tests | `foundry-testing.md`, `fuzzing-and-invariants.md` |
| 10. Economic validation | Is the exploit real and profitable? | Attacker/victim P&L | `economic-security.md` |
| 11. PoC | Can I prove it minimally and reproducibly? | Foundry PoC + run steps | `poc-development.md` |
| 12. False-positive elimination | Is it intentional, known, or a harness artifact? | Rejection or acceptance rationale | `false-positive-elimination.md` |
| 13. Reporting | Can a triager reproduce and accept it? | Professional report | `vulnerability-reporting.md` |
| 14. Outcome | What was proven, and what remains uncertain? | Final audit status | `methodology.md` |

Do not treat the table as a linear script to rush through. Iterate: a finding in Phase 10 may send you
back to Phase 4. Drive every iteration with a specific security question, not a test count.

## How to navigate references

All references are one level deep from `SKILL.md`:

- `references/methodology.md` — all 14 phases, hypothesis prioritization, stopping conditions.
- `references/evm-architecture.md` — proxies, upgrades, tokens, chain-specific execution, RPC differences.
- `references/attack-surface-checklist.md` — function-level audit template and trust-boundary map.
- `references/vulnerability-patterns.md` — protocol-specific pattern starting points (not claims).
- `references/economic-security.md` — accounting, shares, interest, liquidation, profit validation.
- `references/oracle-and-market-data.md` — report lifecycle, AMM/order-book data, snapshot consistency.
- `references/foundry-testing.md` — concrete Foundry commands, cheatcodes, test patterns.
- `references/fuzzing-and-invariants.md` — fuzz, invariant, handler/ghost, differential testing.
- `references/deployed-contract-verification.md` — bytecode/source/history verification workflow.
- `references/external-research.md` — how to research, source catalog, incident comparison table.
- `references/false-positive-elimination.md` — replica traps, harness errors, duplicate checks.
- `references/poc-development.md` — minimal PoC rules and reachability.
- `references/vulnerability-reporting.md` — report structure, classification, severity discipline.
- `references/isobath-lessons.md` — generalized lessons from a real multi-round investigation.
- `references/references-and-sources.md` — authoritative links and what each contributes.

Templates: `assets/hypothesis-template.md`, `assets/audit-checklist.md`,
`assets/vulnerability-report-template.md`, `assets/scope-matrix-template.md`.

Validation script: `scripts/validate_skill.sh` (checks structure and frontmatter; non-destructive).

## Tool selection

Use the tool that answers the question; do not force every tool into every engagement.

- **Foundry** — primary for Solidity unit, fuzz, invariant, differential, fork, and PoC work.
- **Slither** — fast static triage; verify every finding manually (static warnings are not vulnerabilities).
- **Echidna / Medusa** — property-based fuzzing when a property is hard to express as an invariant test.
- **Halmos** — symbolic checking for bounded numeric properties.
- **Mythril / Semgrep / Solhint** — optional, targeted use only.
- **Tenderly / explorers / RPC** — transaction inspection, state reads, verification.
- **Browser / web search** — external research, documentation, postmortems (see `external-research.md`).

If a tool is unavailable (no RPC, no browser, no fork support), state the limitation and use local
deployments, static reasoning, or the available alternative. Never pretend a check ran.

## Subagent strategy

For large targets, delegate **independent tracks** with a specific question, file scope, evidence
requirements, output format, and explicit exclusions:

1. Source & architecture review; 2. economic/accounting analysis; 3. oracle & external dependencies;
4. historical/external research; 5. independent PoC validation.

A lead agent reconciles results. Require independent validation before accepting a finding. If tracks
disagree, investigate the disagreement rather than choosing the most optimistic answer. Subagents must
not repeat the same checklist.

## Deliverables expected from an engagement

- Scope matrix and target profile.
- Source/deployment verification report.
- Function inventory, call graph, trust-boundary map.
- Prioritized hypothesis list with statuses.
- Test suite (unit/fuzz/invariant/differential/fork as appropriate).
- For each candidate: classification, evidence, PoC or rejection rationale.
- Final report: what was tested, proven, not tested, and uncertain.

## Quality bar

- Concrete procedures and expected outputs, not vague encouragement.
- Every claim traceable to source lines, a test, a transaction, or a cited source.
- Independent models derived from documented intent, not copied from the implementation.
- No contradiction between the report and the test results.
- No "suspicious therefore vulnerable" reasoning.

Detailed evaluation scenarios are in `evals/`; run them with the available environment and record
what actually happened. A negative result is a valid outcome.
