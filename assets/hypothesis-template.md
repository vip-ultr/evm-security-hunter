# Hypothesis: <ID> — <short title>

- **Status:** open | kept | rejected | duplicate | out-of-scope | confirmed
- **Protocol / contract / function:** <exact>
- **Source location:** <file:line or verified deployed source>
- **Attack surface:** <lending accounting / liquidation / oracle / token integration / ...>

## Assumption to challenge
<What the code assumes that may be false. State it as a falsifiable sentence.>

## Attacker model
- **Objective:** <what the attacker wants>
- **Controls:** <inputs, actions, market orders, positions>
- **Does NOT control:** <keys, governance, third parties>
- **Starting state required:** <balances, roles, config; and how an ordinary user reaches it>

## Expected failure
<Which invariant breaks, and how you would observe it.>

## Reproduction plan
- **Method:** unit / boundary / fuzz / invariant / differential / fork / integration
- **Test to write:** <name and what it challenges>
- **Falsification condition:** <result that disproves the hypothesis>

## External precedent
<Incident or doc URL and the specific pattern; or "none found". Do not assume the target has the bug.>

## Known-issue / duplicate check
<SECURITY.md / audit report items checked; why this is or is not a variant by root cause.>

## Prioritization
Impact (1-5): · Exploitability: · Reachability: · Cost: · Evidence: · Novelty: · In scope:

## Result
- **Evidence:** <test output, tx call, model divergence>
- **Decision:** <why kept / rejected / confirmed>
