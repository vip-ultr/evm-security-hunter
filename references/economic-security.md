# Economic security and exploit validation

Money-related bugs are usually about **which number is used where**, not about a missing `require`.
This file covers modeling, accounting, and the profit/loss discipline that separates a vulnerability
from an anomaly.

## 1. Identify the economic quantities

List every quantity that represents value or claim:

- principal debt, scaled/indexed debt, pending interest;
- cash held vs actual token balance;
- total shares and per-user shares;
- collateral recorded vs actual token balance;
- collateral value (price × amount) and the price source;
- caps, utilization, rates, liquidation thresholds, liquidation bonus;
- reported depth vs executable depth.

For each, record the unit (raw token units, 6-decimal USD, basis points, WAD), where it is stored, and
who can change it.

## 2. Rounding discipline

For every division, state the direction and who benefits:

| Operation | Direction | Beneficiary if wrong |
|---|---|---|
| debt conversion (scaled × index) | round up for borrower / down for protocol | borrower if down |
| share mint on deposit | round down shares | depositor if up |
| share burn on withdraw | round down assets out | withdrawer if up |
| repay cut | round down debt reduction | borrower if up |
| liquidation seize | round up seized | liquidator if down |
| rate/index growth | round down index | borrower if up |

A protocol can deliberately bias rounding toward safety. Verify the bias is consistent across writes
**and** views; a view that rounds differently can mislead a dependent contract or user.

## 3. Independent reference model

Build the model from documented intent:

- Write out the intended equations in prose/math first (from docs and comments, not by transcribing
  Solidity).
- Implement independently in a test or script with explicit units.
- Compare against the contract over: normal values, boundaries, extremes, and random fuzz.
- Investigate every divergence, including "harmless" rounding differences.

Useful checks: monotonicity, conservation, solvency, bounds, continuity at boundaries, and
per-user vs global consistency.

## 4. Profit-and-loss model for a candidate

For each candidate, fill in:

```
Attacker controls: <inputs / market actions / positions>
Starting state required: <balances, roles, config, market conditions>
Attacker cost: <capital, fees, slippage, gas, time, risk>
Steps: <tx1, tx2, ... (include cross-chain or off-chain steps if any)>
State changes: <what breaks>
Victim: <lenders, borrowers, protocol, other users>
Victim loss: <amount and unit>
Attacker gain: <amount and unit; net of cost>
Repeatable? <yes/no and why>
Reachable under live config? <yes/no + evidence>
In scope? <yes/no + reason>
```

A "profitability" analysis must include realistic costs: slippage, bridge latency, liquidator incentives,
gas, and the fact that an external venue may not be accessible in the same transaction.

## 5. Common economic failure patterns

- **Valuation vs realization:** collateral is valued at a price from venue A but can only be sold on
  venue B with different depth; the liquidation chunk may be unsellable at the modeled price.
- **Two-number accounting:** eligibility uses one value, execution uses another (e.g. health uses
  threshold X while seizure uses price Y).
- **Bad debt timing:** a lender withdraws at a share price that still counts a borrower's debt, before
  the debt is written off.
- **Cap interaction:** per-position limit uses one basis, global cap uses another; dust differences can
  be repeated across addresses.
- **Rate manipulation:** borrowing the last available liquidity raises the rate for existing borrowers.
- **Donation/inflation:** directly transferring assets to a protocol changes a share price or balance
  that the protocol treats as internal accounting.

## 6. Rejecting economic false positives

- A large theoretical number (chunk, cap, depth) is not a loss unless a user can reach that state and
  someone bears a cost.
- A price difference between venues is not a loss until you show the attacker's path and who pays.
- A "no rational liquidator" scenario is a liveness/design observation, not a contract exploit, unless
  an in-scope contract guarantees realizability it does not deliver.
- If the honest off-chain actor refuses to produce the required input (e.g. refuses a dust report), the
  on-chain path is not reachable with that input. Verify with the actual off-chain implementation.

## 7. Evidence standard

Every economic claim needs: the exact function and line, the numeric values (with units), the source of
those values (test output, live call at pinned block, or cited doc), and a control scenario without the
attack for comparison.

See `fuzzing-and-invariants.md` for differential/property testing of these models.
