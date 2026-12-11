# Fuzzing, invariants, and differential testing

Tests are only as strong as the property they check. This file focuses on designing properties and on
the traps that make large test suites misleading.

## 1. Define properties before writing tests

A good property is protocol-level and falsifiable:

- "Total recorded debt equals the sum of all borrowers' debts (within a stated dust bound)."
- "The contract's token balance can cover all withdrawable claims."
- "No loan is liquidatable at birth under the same report used to open it."
- "A partial liquidation cannot leave a solvent position below the threshold plus bonus."
- "quote(size) is monotone/non-decreasing in depth under fixed parameters." (if intended)
- "Implementation output equals the independent model output over the tested domain."

Avoid properties that merely restate an implementation line (e.g. "x == x + 0").

## 2. Handler pattern

```
contract Handler is Test {
    Target t;
    address[] actors;
    uint256 ghost_depositSum, ghost_withdrawSum;
    modifier useActor(uint256 seed) { ... }
    function deposit(uint256 amt, uint256 seed) external useActor(seed) { amt = bound(amt, LO, HI); ... }
}
contract InvariantTest is Test {
    function setUp() public { t = new Target(); h = new Handler(t); targetContract(address(h)); }
    function invariant_solvency() public view { assertGe(...); }
}
```
Track cumulative values with ghost variables and compare them with on-chain accounting. Log call
counts to confirm all functions are exercised.

## 3. Input design

- Use `bound`, not `vm.assume`, to avoid discarding most inputs.
- Include extremes explicitly even when fuzzing: 0, 1, max, band boundaries, chunk multiples,
  `maxSizeChunks ± 1`, decimal boundaries, stale timestamps, empty/zero reports.
- Use time/block delay options if the bug class depends on elapsed time or block number.
- Use multiple actors and real sequences (deposit → borrow → repay → withdraw → liquidate), not isolated
  calls from one address.

## 4. Differential testing

1. Derive the intended model from docs/spec (not by copying Solidity).
2. Implement in a separate function/module.
3. Compare all outputs across a grid + fuzz: boundaries, extremes, random.
4. For any divergence: determine whether the model or the implementation is wrong, and whether the
   difference is exploitable or merely a conservative rounding bias.

Exhaustive integer sweeps are appropriate when the domain is small (e.g. 401×401 = 160,801 pairs);
use property/fuzz tests for larger domains.

## 5. Avoiding misleading evidence

- **Test count is not evidence.** 2000 runs of the same assumption add no information.
- **Replica bugs:** if you reimplement a guard in the test, verify you copied the direction correctly.
  A test-side inversion can produce a phantom vulnerability. Confirm the real code path by a direct
  probe (and remove the probe afterward).
- **Stale artifacts:** force rebuild when behavior contradicts source.
- **Mock divergence:** label mocks; confirm the production token/keeper behavior before claiming a bug.
- **Gas limits:** heavy loops need an explicit large `--gas-limit`; an OutOfGas failure is a harness issue.
- **Rounding direction:** compare raw units with the same scaling; cross-decimal/price comparisons are
  dimensionally invalid unless converted the way the contract converts them.

## 6. Worked negative-result patterns (generalized)

- A "balance grew without Transfer events" observation turned out to be a malformed log topic filter;
  summing indexed Transfer logs matched `balanceOf` deltas exactly. Always verify the query.
- A guard suspected of allowing an unsafe withdrawal was actually a fail-closed revert; the test's
  replica had inverted the condition. Direct probes confirmed the real code path.
- A "depth defect is exploitable" claim failed end-to-end because the position was tiny relative to the
  book, so the max-LTV cap bound regardless of depth; the honest producer also refused dirty reports.

These are reasons to challenge a result, not reasons to stop investigating a genuinely new assumption.

## 7. Output

For each campaign: property, domain, tool/command, result (pass/fail), counterexample (if any), and
which hypothesis it falsifies or supports. Keep negative results with their reasoning.
