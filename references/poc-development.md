# Proof-of-concept development

A PoC converts a hypothesis into evidence. It must be minimal, deterministic, and reproducible by a triager.

## Requirements

1. **Actual vulnerable code path.** Use the real contract source and configuration. Mocks are allowed
   only for external dependencies (tokens, oracles) and must be labeled and justified.
2. **Realistic preconditions.** The attacker starts with plausible balances and no privileged keys.
   If a special state is needed, the PoC shows how an ordinary user reaches it.
3. **Attacker-controlled actions only.** No governance/owner/keeper key unless explicitly in the
   threat model. No manual `vm.store` of impossible state to force the bug.
4. **Demonstrated effect.** Show the broken invariant, unauthorized state change, or transfer of value,
   and measure attacker gain and victim loss.
5. **Deterministic.** Fixed inputs; no reliance on network timing or random RPC state. Fork tests pin a
   block and record chain/addresses/config.
6. **Self-contained instructions.** Exact command, expected failure/pass output, and any flags (e.g. a
   large `--gas-limit` for heavy loops).

## Structure of a good PoC test

```
setUp():
  deploy real contracts with production-equivalent params
  deploy labeled mocks for external dependencies only
  fund actors; approvals
  post a valid, honestly-produced external input if the system requires one

test_exploit():
  record control state
  execute attacker sequence (tx1..txn)
  assert the violated invariant / unauthorized effect
  log attacker gain and victim loss (with units)
```

Include a control test without the attack when the delta matters.

## Reproducing deployed configuration

- Match constructor/initializer arguments, parameters, token decimals, oracle settings.
- If live state cannot be forked, deploy locally from the verified source and supply read-only live
  values where needed; state what was approximated.
- Record chain, block, and addresses for any live-derived numbers.

## Common PoC mistakes

- Testing a replica of the vulnerable function instead of the contract itself.
- Using a mock token whose behavior differs from the supported asset in a relevant way.
- Converting units incorrectly (raw units vs 6-decimal USD vs WAD vs basis points).
- Forcing the state with a cheatcode and calling that "reachability".
- Reverting before the claimed impact and forgetting to check.
- Leaving diagnostic probes in production source files.
- A test that passes only because the harness itself is wrong (inverted guard, stale build).

## Validation before reporting

- Re-run from a clean build (`forge test --force --no-cache` or equivalent) and confirm recompilation.
- Run the PoC against a fixed version (if a patch exists) and confirm it fails/passes as expected —
  i.e. the PoC is sensitive to the root cause.
- Have a second agent reproduce it from the written instructions without extra context.

## Output

PoC file path, test name, command, expected output, measured values, and the root-cause line it proves.
