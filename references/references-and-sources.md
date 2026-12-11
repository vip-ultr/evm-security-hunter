# Authoritative sources and what each contributes

Links verified or consulted during skill authoring (2026-12). Re-check current versions before relying
on tool-specific commands or fields.

## Agent skill authoring

- Agent Skills specification — https://agentskills.io/specification
  Required SKILL.md frontmatter (`name`, `description`), optional fields, directory layout, progressive
  disclosure (metadata → instructions → resources), one-level-deep file references, validation.
- Documentation index — https://agentskills.io/llms.txt
  Use to discover all spec pages.
- OpenAI skills repository — https://github.com/openai/skills
  Note its README states the repo is deprecated; current examples are in `openai/plugins`.
- OpenAI plugins (Codex/ChatGPT) — https://github.com/openai/plugins
- OpenAI Codex plugins build guide — https://developers.openai.com/codex/plugins/build
  Current packaging conventions; portable `plugin.json`; `extensions.com.openai` overlay.
- OpenAI plugin skills guide — https://developers.openai.com/plugins/build/skills
- `agents/openai.yaml` example — https://raw.githubusercontent.com/openai/skills/main/skills/.system/openai-docs/agents/openai.yaml
  Interface schema (`interface.display_name`, `short_description`, `default_prompt`) and optional
  `dependencies.tools`. Treat as optional metadata; core instructions must remain in SKILL.md.
- OpenAI systematic skill evals — https://developers.openai.com/blog/eval-skills

## Solidity and EVM

- Solidity documentation — https://docs.soliditylang.org/
  Integer division/rounding, `unchecked`, ABI encoding, data locations, `delegatecall`, custom errors.
- Ethereum developer documentation — https://ethereum.org/en/developers/docs/
  EVM, gas, accounts, contracts, transactions.
- EIPs — https://eips.ethereum.org/
  EIP-20 (tokens), EIP-712 (typed data), EIP-1967 (proxy slots), EIP-4626 (vaults).

## Testing and analysis tools

- Foundry book — https://book.getfoundry.sh/
  Commands, cheatcodes, fuzz/invariant/fork testing. Useful pages: `forge/invariant-testing`,
  `forge/fuzz-testing`, `forge/fork-testing`, `forge/cheatcodes`.
- Slither — https://github.com/crytic/slither
  Static analysis; triage warnings manually.
- Echidna — https://github.com/crytic/echidna
  Property-based fuzzing.
- Medusa — https://github.com/Consensys/medusa
  Parallelized property-based fuzzing.
- Halmos — https://github.com/a16z/halmos
  Symbolic testing for bounded properties.
- OpenZeppelin docs — https://docs.openzeppelin.com/
  Standard implementations and their documented assumptions.
- Trail of Bits publications — https://github.com/trailofbits
  Security research, tools, and audits.
- Consensys Diligence — https://consensys.io/diligence/
  Audits and postmortems.
- SWC registry — https://swcregistry.io/
  Common weakness enumeration for smart contracts.
- SCSVS — https://scs.vercel.app/
  Smart Contract Security Verification Standard.

## Research note

Some URLs may change. Prefer primary sources and original postmortems over secondary summaries.
When the environment cannot reach a source, record that limitation rather than inventing a citation.
Tool flags and schema fields should be confirmed against the installed/tool's current documentation.
