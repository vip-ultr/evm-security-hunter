# Oracle and market-data analysis

Focus on **which component is trusted for what**, and on consistency between snapshots taken at
different times or venues. Off-chain failures are only interesting when they expose an in-scope
contract weakness.

## 1. Report lifecycle

For signed or externally sourced reports, trace the full lifecycle:

1. **Creation** — who creates the report, from what inputs, with what aggregation?
2. **Validation** — signature, signer allow-list, EIP-712 domain/typehash, `ecrecover` zero check,
   malleability, chain/contract binding.
3. **Freshness & ordering** — timestamp bounds (future/past), monotonicity, replay protection, nonce.
4. **Circuit breaker** — jump limit vs previous value, walk/recovery behavior, stale-lock scenarios.
5. **Replacement** — what happens to old reports when a new one lands; can an old report be replayed.
6. **Consumption** — every contract that reads the report and which fields it uses.

Record which fields are **validated on-chain** and which are **trusted from the signer**. The latter
is usually a keeper-trust assumption, not a contract vulnerability.

## 2. Same report, different interpretations

A common in-scope bug class: two functions consume the same report but apply different checks.

- One uses a floored value while another uses raw; one treats zero as "no data" while another treats it
  as a real value; one applies a cap while another omits it.
- One reads `params()` at a different point in a position's lifecycle than another.
- Eligibility (liquidation/health) uses one threshold; execution (seizure/repay) uses another.

Verify each such divergence is intentional and fail-safe. If it is not, build a sequence that exploits it.

## 3. Snapshot consistency

When a system combines multiple reads:

- **Within a block:** independent `eth_call` requests at `latest` are not atomic. A swap or state change
  between them can produce a synthetic profile that never existed in one block. Pin a block when
  consistency matters; otherwise test the interleaving explicitly.
- **Across venues:** two order-book snapshots with different timestamps can disagree. Test the merge
  when one has a cancellation the other does not; check negative remainders, not only double counting.
- **Rolling windows:** a minimum over a window suppresses transient spikes but can lock in a persistent
  skew; a maximum can be gamed by a short-lived spoof. Determine whether an attacker can keep the
  spoof present in every sample, and for how long.

A local merge discrepancy is not enough: trace it into the signed report and then into `caps()`,
`quote()`, borrow limits, or liquidation sizing on-chain. If the honest producer refuses to sign the
discrepant value, the path is not reachable.

## 4. Price sources and basis

Identify every price used:

- perp mid / mark / oracle from a derivatives venue;
- spot pool marginal price and executable output from an AMM;
- depth-weighted or TWAP price constructed off-chain;
- the value finally consumed on-chain by `price()`/`valueUsd()`.

Document which one the protocol uses and why. A perp-vs-spot basis may be a known, accepted design
assumption; a valuation-vs-realization mismatch is a different question. Do not report a difference
merely because two numbers differ — prove the in-scope consequence.

## 5. AMM depth computation checks

When off-chain code computes AMM depth from pool state:

- confirm pool address, fee tier, token0/token1 ordering, and decimals;
- recompute marginal price from `sqrtPriceX96` independently;
- account for concentrated liquidity: active liquidity only inside the current tick range;
- cap payout at the pool's actual token balance;
- walk initialized ticks with correct `liquidityNet` sign and direction;
- check consistency of all reads (same block) and test a straddling swap explicitly.

## 6. Testing checklist

- Replay/malleability/future-timestamp boundary tests.
- Stale report: which functions fail closed, which keep working.
- Zero/extreme fields: zero price, empty bands, non-monotonic bands, max sigma/tail within governance bounds.
- Cross-field domain separation: changing any field changes the digest.
- Two consumer functions compared over the same report grid; log divergences.
- End-to-end: attacker action → market state → producer observation → signed report → `post()` → engine
  → market function → economic consequence, with values at each stage.

## 7. Evidence standard

For oracle claims, cite: chain, contract, pinned block, `eth_call` result or transaction, the keeper code
path, and the on-chain function that consumes the value. Separate "keeper could sign a bad value" from
"the contract accepts a bad value it should reject".
