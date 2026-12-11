# EVM architecture and chain-specific behavior

EVM compatibility does not mean identical infrastructure. This file lists what to verify rather than
assuming. Do not hardcode chain IDs, addresses, tokens, RPC URLs, or precompile availability.

## 1. Chain execution and infrastructure

Verify, per target chain:

- **Consensus / finality / block time** — affects timestamp-based logic and liquidation windows.
- **Gas model and fee market** — EIP-1559 support, base fee, priority tips; some L2s differ.
- **Header/RPC compatibility** — some clients cannot fork certain chains locally (e.g. nonstandard
  Cancun/blob-gas fields). If forking fails, use read-only `eth_call`/`eth_getLogs` plus local redeploy.
- **Precompiles** — available set and behavior differ; some chains add custom precompiles for native
  cross-chain reads. Do not assume a precompile exists or behaves like Ethereum's.
- **Block building / sequencing** — L2 sequencers may affect transaction ordering and reorg assumptions.
- **Contract size / code deposit / CREATE2** — confirm behavior if deployment analysis matters.

## 2. Token representations

Verify each supported asset explicitly:

- canonical address on that chain and whether it is a bridge representation of a foreign asset;
- decimals (including unusual values), `name`, `symbol`, `totalSupply`;
- implementation behind proxies; upgradeability and admin;
- transfer semantics: standard bool return, no-return (older tokens), false-returning tokens,
  fee-on-transfer, rebasing, reflection, share/index-based balance, callbacks/hooks;
- how the protocol credits incoming amounts: requested amount vs measured balance delta.

A "balance changed without a Transfer event" observation is **not proof of rebasing** — verify by
summing indexed Transfer logs (correct topic encoding) and comparing with `balanceOf` deltas. Broken
topic filters are a common source of false anomalies.

## 3. Cross-chain asset basis

When collateral is a bridged representation of an asset whose price is discovered on another venue:

- establish token identity (is chain A asset the same claim as chain B asset?);
- discover the actual pools/markets and fee tiers; verify token0/token1 ordering and decimals;
- compute marginal price from `sqrtPriceX96` independently (decimals and ordering matter);
- compare executable output for realistic trade sizes, not only the marginal price;
- distinguish a thin-pool artifact from a structural depeg before drawing conclusions.

## 4. Oracles and external data

- Identify whether price comes from a contract (on-chain oracle) or an off-chain signed report relayed
  on-chain.
- For signed reports: digest domain separation, signer allow-list, replay protection, monotonicity,
  freshness, jump/circuit-breaker rules, and which fields are validated vs trusted.
- For on-chain oracles: TWAP window, manipulation cost, update permissions, stale handling.
- Record which components consume the same report and whether they interpret it consistently.

See `oracle-and-market-data.md`.

## 5. Upgradeability and roles

- Proxy pattern (transparent, UUPS, beacon, minimal) and upgrade authority.
- Timelocks, multisigs, emergency pause, guardian roles.
- Whether parameter changes apply immediately to open positions.
- Whether a role change leaves stale state (old keeper's reports, old implementation storage).

## 6. RPC and tooling caveats

- Use pinned block numbers for historical reads; record block and timestamp.
- Some RPCs throttle `eth_getLogs`; page carefully and verify topic filters.
- `eth_call` at `latest` is not atomic across multiple requests; a state change between calls can
  produce a synthetic snapshot. Pin a block when consistency matters.
- Local build settings (optimizer, viaIR, EVM version) affect bytecode size and sometimes behavior;
  match them for bytecode comparison.

## 7. What to record in the target profile

```
Chain: <name / id>, RPC: <endpoint>, block pinned: <n>
Contracts: <address -> role / verified source / implementation>
Tokens: <address -> decimals / proxy / transfer semantics>
Price source: <contract or signed report> / freshness rule / trust owner
Roles: <owner / keeper / guardian> / key custody / timelock
Fork support: yes/no + limitation
Notable chain differences: <...>
```
