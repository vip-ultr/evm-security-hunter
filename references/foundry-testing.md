# Foundry testing reference

Use Foundry as the primary harness for Solidity projects. Commands below are typical patterns; verify
flags against the installed version (`forge --help`) because options change between releases.

## 1. Project setup and build

```
forge build                              # compile
forge test                               # run all tests
forge test --mc <Contract>               # one contract
forge test --mt <testName> -vv           # one test with logs
forge test --force --no-cache             # force a true clean rebuild when bytecode is disputed
```
When a rebuild is disputed, confirm the compiler actually ran: look for "Compiling N files".
"No files changed, compilation skipped" means you may be testing a stale artifact.

## 2. Cheatcodes (vm)

Common: `vm.warp`, `vm.roll`, `vm.prank`/`startPrank`/`stopPrank`, `vm.deal`, `vm.addr`,
`vm.sign`, `vm.expectRevert`, `vm.mockCall`, `vm.store`/`vm.load`, `vm.createFork`,
`vm.selectFork`, `vm.assume`, `bound` (forge-std). Use interfaces or cheatcode addresses consistently.

Signing example pattern:
```
(uint8 v, bytes32 r, bytes32 s) = vm.sign(pk, digest);
target.post(market, report, v, r, s);
```

## 3. Unit and boundary tests

- One behavior per test; descriptive names (`test_zeroRepayReverts`).
- Table-driven sweeps for integer domains small enough to enumerate.
- Values: 0, 1, min, max, just below/above thresholds, powers of two, decimal boundaries.
- Use exact raw-unit comparisons; do not compare across different decimals/prices without conversion.

## 4. Fuzz tests

```
function testFuzz_x(uint256 amount) public {
    amount = bound(amount, 1, MAX);   // prefer bound over vm.assume
    ...
}
```
Foundry config: `[fuzz] runs = ...`. Log the failing input with `-vv` and rerun with `--rerun`.

## 5. Invariant tests

```
targetContract(address(handler));
function invariant_solvency() public view { assertGe(...); }
function afterInvariant() public view { /* end-of-run aggregate */ }
```
Use handlers to constrain inputs, ghost variables to track cumulative off-chain state, multiple
actors, and `[invariant] runs/depth/fail_on_revert/shrink_run_limit`. Advanced options (version
dependent): `check_interval`, `max_time_delay`, `max_block_delay`, `gas_starvation_weight`,
optimization-mode invariants returning `int256`. Confirm support in the installed version before use.

Common invariants: conservation, solvency, monotonicity, bounds, access control, state consistency.

## 6. Differential tests

Implement an independent reference model in the test file and assert equality across a grid:
```
assertEq(q.chunkUsd, ref.chunkUsd, "chunk");
...
```
Also fuzz the inputs. A passing differential test is evidence that the implementation matches the
derived model; a failing one must be investigated (model error vs implementation bug).

## 7. Fork tests

```
forge test --fork-url <RPC> --fork-block-number <BLOCK> -vv
```
Record chain, block, addresses, and config. If the RPC/client cannot be forked (header incompatibilities),
state the limitation and use local deployment with the same source and constructor args plus read-only
live calls for the numbers you cannot reproduce.

## 8. Gas / OutOfGas pitfalls

Heavy deterministic loops (thousands of iterations) can hit default gas limits. Use
`forge test --gas-limit <large>` for those specific tests and record it in the run instructions. A test
failing OutOfGas without the flag is not a protocol bug.

## 9. Diagnosing "impossible" test results

- Confirm the deployed test contract is from the current source (`--force --no-cache`).
- Verify the low-level call selector and decode revert data (`bytes4 sel; assembly { sel := mload(add(ret,32)) }`).
- Insert a temporary, clearly removable probe in the **test**, then remove it; if you must probe
  production source, restore it to git HEAD before finishing.
- Never leave probe code in contract sources.

## 10. Recording evidence

For every test: command, output excerpt, build confirmation, and what hypothesis it challenges.
Keep failing experiments in the log with the reason they failed — negative results are evidence.
