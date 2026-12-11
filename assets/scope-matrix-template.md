# Scope matrix template

Copy into the engagement root and fill before any testing.

## Engagement

| Item | Value |
|---|---|
| Protocol | <name> |
| Program / authorization | <URL or document> |
| Scope doc | <path/URL> |
| Bounty status | <open / closed / unknown> |
| Severity definitions | <summary + URL> |
| Proof requirement | <PoC / report / both> |
| Disclosure channel | <...> |
| Safe testing rules | <local fork / testnet only; no live state changes> |

## Contract matrix

| Component | Contract/address | Chain | Version | In scope? | Evidence | Notes |
|---|---|---|---|---|---|---|
| Core contract 1 | | | | | | |
| Core contract 2 | | | | | | |
| Proxy / implementation | | | | | | |
| Frontend / app | | | | | | |
| Keeper / off-chain service | | | | | | |
| Governance / timelock | | | | | | |
| Third-party token / oracle | | | | | | |
| Bridge / external protocol | | | | | | |

## Exclusions

| Excluded item | Source (known-issue list / scope doc) | Relevance to hypotheses |
|---|---|---|
| | | |

## Threat model decisions

- Privileged keys (owner/governance/keeper): in scope? <no unless stated>
- Malicious keeper / off-chain producer: in scope? <no unless contract validation is weak>
- Third-party token misbehavior: in scope? <only supported assets + contract boundary>
- Frontend/UI: in scope? <no>

## Rules of engagement reminders

- No destructive or state-changing transactions on production.
- No DoS, spam, phishing, social engineering, or third-party targeting.
- Use local deployments, testnets, authorized forks, read-only RPC calls.
- If scope/authorization is unclear: ask before acting.

## Sign-off

Investigator: <...>  Date: <...>  Scope confirmed by: <...>
