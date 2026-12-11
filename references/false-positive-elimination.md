# False-positive elimination

Before reporting, try hard to disprove the candidate. A finding that survives is far more credible.

## 1. Is it real?

- Is the behavior intentional / documented? Check the protocol's SECURITY.md, docs, comments, and tests.
- Is it a known issue or a renamed variant? Compare root cause, not names.
- Is it fixed in the deployed version? Verify source and bytecode, not just repo comments.
- Is the function reachable by the assumed caller under live configuration?
- Does the attacker actually have the assumed privilege, token, capital, or signature?
- Does the impact require a key compromise or malicious third party that is out of scope?

## 2. Is the test honest?

- Does the test deploy the current source? Force rebuild if behavior contradicts source.
- Does it exercise the real function, or a replica? Replicas can invert conditions silently.
- Are mocks labeled and do they match production behavior for the relevant property?
- Are units and scaling consistent (decimals, USD e6, WAD, basis points)?
- Is the failure a harness artifact: OutOfGas, a bad topic filter, a malformed signature, a stale
  artifact, a missing approval, a wrong selector, an unhandled revert?
- Did a probe inserted for diagnosis get removed, and is contract source restored to HEAD?

## 3. Is the exploit economically real?

- Compute attacker cost (capital, fees, slippage, gas, bridge latency, time) and benefit.
- Compare with a control scenario (no attack) under identical conditions.
- Verify the victim really loses value, not just that a number changes.
- Check reachability of the required state by ordinary user actions; a manually injected impossible
  state is not an exploit.
- Determine whether a rational actor would execute; "theoretically possible" is not enough.

## 4. Is it in scope?

Map the root cause to a component:

| Root cause | Component | In scope? |
|---|---|---|
| Contract accepts a bad signature | in-scope contract | usually yes |
| Keeper signs a bad value from public inputs | off-chain keeper | no, unless contract should reject it |
| Oracle feed is wrong | third-party feed | no |
| Governance sets unsafe params | privileged key | usually no |
| Token has unusual transfer behavior | third-party token | only if supported asset + contract boundary failure |

A keeper or frontend bug is useful only if it reveals an in-scope contract weakness. State which
component is actually broken.

## 5. Duplicate discipline

A different code path is not automatically a different root cause. Compare:

- the violated assumption;
- the affected invariant;
- the attacker capability;
- the economic consequence.

If two of these match a known finding, treat it as a duplicate/variant and do not report it as new.

## 6. Independent challenge

Use a second path: a fresh test, an independent model, or a subagent with the same evidence but no
prior commitment to the finding. Ask it to disprove the candidate. If it finds a discrepancy, resolve
it before proceeding. Document disagreements.

## 7. Decision record

```
Candidate ID:
Claim:
Disproof attempts: <list with result>
Why it survived / why rejected:
Component and scope:
Final status: confirmed | plausible | rejected | duplicate | out-of-scope | unresolved
```
