# Attack surface and function-by-function checklist

Use this to turn a function list into an attack surface. Fill one block per externally accessible
function, then build the interaction graph.

## Function block template

```
Function: <name>(<params>)
Visibility / mutability: <external/public/view/pure/payable>
Threat model: who may call it? <anyone | allowed set | role | internal-only via X>
Access control: <modifier, role check, allow-list>
Preconditions: <what must be true before it succeeds>
State read: <variables, mappings, external views>
State written: <variables, mappings, events>
External calls: <tokens, oracles, other contracts, low-level calls>
Arithmetic: <operations, casts, divisions, exponentiation>
Rounding direction: <floor / ceil / toward zero / per contributor>
Revert conditions: <explicit requires, custom errors, underflow/overflow, external reverts>
Invariants that must remain true afterwards: <...>
Trust assumptions: <what it assumes about caller / token / oracle / config>
```

## Interaction graph

For each pair of functions that touch the same state, ask:

1. Does one write a variable that the other reads under different assumptions?
2. Does one update accounting (debt, shares, cash) without updating the related variable?
3. Does one calculate value with a different rounding direction than the other?
4. Do they read the same configuration or oracle report at different points in a position's lifecycle?
5. Do they apply different checks to the same external input (e.g. one requires depth, one does not)?
6. Do they disagree about what "zero" means (no report, zero price, empty book, dust debt)?
7. Can partial execution leave state inconsistent (external call failure, try/catch, low-level call)?
8. Does one rely on another having been called first (accrual, sync, approval, initialization)?

Draw arrows: `A --writes X--> B reads X`, label with the assumption. Focus on arrows where the
assumption can fail.

## Post liquidation / accounting check

For lending-style systems, verify the same numbers are used consistently:

- health/threshold calculation vs liquidation calculation (same price? same rounding? same threshold?);
- debt used for eligibility vs debt reduced during execution;
- collateral valued at entry vs at liquidation (including pending interest);
- bad-debt write-off vs share price used by withdrawing lenders;
- cash tracked internally vs actual token balance (donations, direct transfers);
- global caps vs per-position checks (rounded-up recorded debt or raw principal?).

## Privileged functions

- Who can call; is the role unique; can it be changed; is there a timelock?
- Does the function apply to existing positions or only new ones?
- Does it leave stale snapshots (old keeper report, old price, old parameters)?
- Is key compromise explicitly out of scope? If yes, do not report it as a finding.

## Trust-boundary map

For every boundary, record who is trusted and what happens if that trust is violated:

| Boundary | Trusted party | What is trusted | Enforced on-chain? | In scope? |
|---|---|---|---|---|
| Signed report | keeper | price, depth, volatility | signature + freshness + jump | contract validation only |
| Token transfer | token contract | amount == credited | bool return check | supported assets only |
| Router/bridge | external protocol | message authenticity | ... | usually out of scope |
| Governance | owner/governance | parameter safety | access control | key compromise out of scope |

## Output

- Function inventory (one block per function).
- Labeled interaction graph.
- List of candidate invariants, each tied to a specific pair/group of functions.
- Ranked list of boundaries where a violated assumption would matter in-scope.
