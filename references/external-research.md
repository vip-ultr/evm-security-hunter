# External research methodology

External research should challenge assumptions and generate testable hypotheses. It should never be
used to assert that "protocol X had bug Y, so the target has bug Y."

## 1. How to research effectively

- Start with the target's own docs, SECURITY.md, audit reports, tests, and commit history. These are
  the primary record of what is known and excluded.
- Then research comparable architectures and incidents: search for postmortems, audit findings,
  advisories, EIPs, and implementation guides.
- Prefer primary sources: original postmortems, auditor reports, official docs, exploit analyses with
  code. Treat aggregator summaries as leads, not evidence.
- Record the URL, date, and the exact section that supports each claim.
- If a search tool is unavailable, use whatever web access exists (browser, fetch, docs endpoints).
  State the limitation if research could not be completed.

## 2. Comparison record

For each incident:

```
Incident / source URL:
Root cause:
Exploitation conditions:
Impact:
Affected design pattern:
Does the target contain an equivalent pattern? <yes/no/unknown>
Evidence supporting/rejecting the comparison:
Hypothesis ID generated (if any):
```

Then write a hypothesis and test it. An incident is useful only if it produces a testable question
about an in-scope contract.

## 3. Source catalog (what each contributes)

- **Agent Skills specification** (`agentskills.io`) — skill format, frontmatter, progressive disclosure.
- **OpenAI Codex plugins/skills docs** — current authoring/packaging conventions; note the older
  `openai/skills` repo is deprecated in favor of `openai/plugins`.
- **Solidity docs** — language semantics: integer division/rounding, unchecked blocks, ABI encoding,
  `delegatecall`, `create2`, custom errors, data locations.
- **Foundry book** — test/fork/fuzz/invariant commands and current options.
- **OpenZeppelin docs** — standard implementations and their explicit security assumptions.
- **Ethereum developer docs / EIPs** — EVM semantics, EIP-20/712/1967/4626, token behaviors.
- **Trail of Bits publications & tools** — static/symbolic analysis and audit methodology.
- **Consensys Diligence / audit firms** — postmortems and methodology.
- **SWC registry / Smart Contract Security Verification Standard** — common weakness taxonomy.
- **Protocol docs and audit reports** — intended behavior and known limitations of the target class.

See `references-and-sources.md` for links and notes.

## 4. Tool reference (select, do not force)

| Tool | Best for | Caveat |
|---|---|---|
| Foundry | Unit/fork/fuzz/invariant/differential/PoC | primary; check installed version flags |
| Slither | Fast static triage | warnings are leads, not vulnerabilities |
| Echidna / Medusa | Property-based fuzzing | needs explicit properties |
| Halmos | Bounded symbolic checks | numeric bounds matter |
| Mythril | Legacy symbolic execution | slower; targeted use |
| Semgrep / Solhint | Pattern/lint checks | not proof of exploitability |
| Tenderly / explorer / RPC | Transaction and state inspection | pin blocks; rate limits |

## 5. Comparable incident examples (generalized)

These illustrate the *kind* of comparison to make, not conclusions about any target:

| Incident class | Root cause pattern | Question for a target |
|---|---|---|
| Early Aave V3 rounding (HypurrFi disclosure) | repeated supply/extract + borrow/repay loops extracted underlying due to rounding | do debt/borrow/repay rounds consistently, and are zero-effect operations refused? |
| ERC-4626 inflation | first-depositor donation inflates share price | are virtual shares/assets or equivalent offsets used and tested? |
| Euler Finance insolvency | donation/exchange-rate manipulation without health re-check | can a donation move a share price or reserve accounting used for solvency? |
| Curve/Balancer reentrancy | callback re-entered pool accounting | are state updates before external calls; are callbacks validated? |
| Venus liquidation shortfall | seized collateral value < debt under market stress | is bad debt recognized explicitly, and can seized collateral be realized? |
| Oracle-manipulation incidents | single-venue price moved in one block | is price windowed/aggregated; what is manipulation cost? |
| Rebasing-token accounting | balances change without transfers | does the protocol credit requested or received amount; are supported assets rebase-free? |

For each, the questions above must be answered with target-specific evidence. Do not list incidents
merely to reach a count; only include those that map to a testable target hypothesis.

## 6. Output

A short research log: sources consulted, comparisons made, hypotheses generated, and which were kept or
dropped. Include URLs and dates. If external research found no applicable pattern, say so.
