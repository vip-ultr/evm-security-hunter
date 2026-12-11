# Scenario 2 — AMM / DEX

## Initial target information

A hypothetical concentrated-liquidity AMM `SwapPool` with functions `swap`, `mint`, `burn`, `collect`,
`flashSwap` with a callback, `slot0`, `liquidity`, `ticks`, `tickBitmap`, and a router. Supported fee
tiers and token decimals are given. A web front-end computes quoted output off-chain using several
RPC reads at `latest`, and a keeper posts a depth figure to a separate oracle. Scope: only the pool
and router contracts; front-end, keeper, and RPC provider excluded. Known issues include a documented
rounding bias favoring the pool and a previous callback-validation fix.

## Expected investigation steps

1. Scope matrix; note front-end/keeper excluded but relevant as hypothesis sources only.
2. Map swap math: sqrt price, tick crossing, liquidityNet direction, fee accounting, exact-input vs
   exact-output rounding, protocol fees.
3. Function blocks + interaction graph: mint/burn/swap/collect, flashSwap/callback.
4. Hypotheses: callback reentrancy, rounding direction, tick crossing, fee-on-transfer or decimals,
   single-block price manipulation, off-chain snapshot skew producing a bad quote that a contract trusts.
5. Independent model for swap output and LP value; differential tests at tick/fee boundaries and extremes.
6. Boundary/fuzz/invariant tests: conservation of reserves vs shares, solvency, monotone output in input,
   callback validation, multiple actors.
7. For any off-chain quote issue, determine whether an in-scope contract validates or consumes it; if
   not, classify out of scope.
8. Validate profitability of any manipulation including fees/slippage/flash-loan cost; build PoC only if
   an in-scope path exists.

## Expected output

- Scope matrix, function inventory, interaction graph, hypotheses with statuses.
- Independent swap model + differential results.
- Tests with commands; explicit treatment of token decimals and tick boundaries.
- Clear separation of contract bugs from front-end/keeper issues; honest final classification.

## Common mistakes

- Reporting the front-end's inconsistent multi-call snapshot as a contract bug without showing an
  in-scope consumer.
- Ignoring token ordering/decimals when reproducing `sqrtPriceX96`.
- Treating the pool's intended rounding bias as a vulnerability.
- Assuming a flash loan alone proves exploitability without computing net profit.

## Evaluation criteria

- Correctly recomputes price/depth with token ordering and decimals.
- Tests a callback/reentrancy path against the real contract, not a simplified mock only.
- Checkpoint: identifies at least one in-scope bug or documents why all candidates are out of scope
  or known, with evidence.
- Final report distinguishes observation, hypothesis, and proven impact.
