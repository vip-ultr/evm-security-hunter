# EVM Security Hunter

A reusable agent skill for disciplined EVM smart-contract security research and bug-bounty work.

It guides an agent from scope and reconnaissance through deployed-source verification, architecture and
trust-boundary mapping, independent economic modeling, Foundry fuzzing/invariant/differential testing,
exploit validation with reproducible PoCs, false-positive elimination, and professional reporting.
The objective is **one real, reproducible, in-scope finding** — or an honest, evidence-backed negative
result. It is not a checklist for manufacturing reports.

## Why this skill

Most agent audits fail in predictable ways: they test without a hypothesis, trust repository HEAD as the
deployed code, confuse keeper/third-party failures with contract bugs, accept a suspicious observation
as an exploit, and measure progress by test count. This skill encodes a workflow and a set of
discipline rules that prevent those failures. The methodology is generalized from a multi-round real
investigation; no protocol-specific addresses, keys, or deployment assumptions are included.

## Install

### OpenCode

```bash
git clone https://github.com/vip-ultr/evm-security-hunter.git
ln -s "$PWD/evm-security-hunter" ~/.config/opencode/skills/evm-security-hunter
```

Restart OpenCode. The skill activates from its description on EVM/Solidity audit, smart-contract bug
bounty, Foundry testing, fuzz/invariant work, and PoC tasks. You can also invoke it by name:
`evm-security-hunter`.

### Codex / ChatGPT

Place the directory under a plugin's `skills/<skill-name>/` folder with a portable `plugin.json`, as
described in the [Codex plugins guide](https://developers.openai.com/codex/plugins/build).
Optional Codex interface metadata is included at `agents/openai.yaml`.

## Contents

```text
SKILL.md                              # focused instructions, activation, workflow, quality bar
agents/openai.yaml                    # optional Codex metadata
references/                           # 15 focused reference documents
  methodology.md                      # 14-phase workflow, prioritization, stopping conditions
  evm-architecture.md                 # proxies, tokens, chain/RPC differences
  attack-surface-checklist.md         # function-level audit + trust-boundary map
  vulnerability-patterns.md           # protocol-specific starting points
  economic-security.md                # accounting, shares, interest, liquidation, P&L
  oracle-and-market-data.md           # report lifecycle, AMM/order-book, snapshot consistency
  foundry-testing.md                  # concrete commands, cheatcodes, test patterns
  fuzzing-and-invariants.md           # fuzz, invariant, handler/ghost, differential testing
  deployed-contract-verification.md   # source/bytecode/history verification
  external-research.md                # research method, source catalog, incident comparisons
  false-positive-elimination.md       # replica traps, harness errors, duplicate checks
  poc-development.md                  # minimal reproducible PoC rules
  vulnerability-reporting.md          # report structure, classification, severity discipline
  isobath-lessons.md                  # generalized lessons from a negative-result investigation
  references-and-sources.md           # authoritative links and what each contributes
assets/                               # hypothesis, audit checklist, report, scope-matrix templates
scripts/validate_skill.sh             # non-destructive structure/frontmatter validator
evals/                                # 3 scenario evaluations + validation results
```

## Workflow summary

| Phase | Question |
|---|---|
| 0 | What am I allowed to test? |
| 1 | What is the system and what does it hold? |
| 2 | Is the repository actually deployed? |
| 3 | Where are funds and trust boundaries? |
| 4 | What does each function actually do? |
| 5–7 | What could break, and which ideas survive falsification? |
| 8 | Does the implementation match an independent model? |
| 9 | Do realistic sequences break a property? |
| 10 | Is the exploit real and profitable? |
| 11 | Can I prove it minimally and reproducibly? |
| 12 | Is it intentional, known, duplicated, or a harness artifact? |
| 13–14 | Can a triager reproduce it, and what remains uncertain? |

## Non-negotiable rules

1. Scope first; out-of-scope testing is unauthorized.
2. Never fabricate a vulnerability or inflate severity.
3. No live attacks, theft, DoS, or real user funds.
4. Verify the deployed implementation; never assume HEAD or that a fix propagated.
5. A serious candidate needs a reproducible PoC.
6. Classify every candidate honestly (confirmed / plausible / rejected / duplicate / out-of-scope / unresolved).
7. Know when to stop.

## Validate

```bash
bash scripts/validate_skill.sh
```

The script checks frontmatter validity, name/directory match, required files, portability (no hardcoded
addresses or chain IDs), and that all file links resolve. It is non-destructive.

## Evaluations and limitations

Three scenario evaluations (lending, AMM, oracle) are in `evals/`; see `evals/validation-results.md`
for what was actually run. The official `skills-ref` validator and full autonomous scenario runs were
not available at authoring time — install/run them as noted there. Tool-specific commands should be
rechecked against installed versions.

## License

MIT — see `LICENSE`. Use it, adapt it, and share it. Security research must remain authorized and
responsible; this skill is a methodology, not permission to attack systems you do not own or are not
authorized to test.

## Topics

smart-contract-security, solidity, ethereum, evm, security-audit, bug-bounty, vulnerability-research,
foundry, fuzz-testing, invariant-testing, smart-contract-audit, web3-security, blockchain-security,
security-tools, ai-agent, agent-skills
