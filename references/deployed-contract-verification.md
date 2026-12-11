# Deployed-contract verification

**Question:** Is the repository source the code that is actually deployed, and did fixes reach every path?

Never assume HEAD is deployed. This workflow produces a verification report with an explicit confidence level.

## 1. Establish the deployed identity

Record for each in-scope contract: chain, address, verified source status, compiler version, optimization
settings, and constructor/initializer arguments. Use the program page, official docs, or deployment
transactions. Use an explorer API (e.g. `getsourcecode`) or Sourcify where available.

Example explorer request (generic pattern; replace endpoint/address):
```
curl -s "<EXPLORER_API>?module=contract&action=getsourcecode&address=<ADDR>"
```
Note: many explorers return a standard-JSON object with multiple source files. Identify the file that
defines the target contract; do not compare the wrong file.

## 2. Compare source faithfully

Normalize whitespace before comparison (line endings, spaces, indentation differ between explorer and
git):
```python
import json
raw = ...                     # explorer SourceCode string
if raw.startswith('{{'):
    j, _ = json.JSONDecoder().raw_decode(raw[1:])
    src = j['sources'][target_file]['content']
else:
    src = raw
norm = lambda s: ''.join(s.split())
print(norm(src) == norm(open(local_path).read()))
```
A whitespace-normalized match is strong evidence of source equivalence. A mismatch requires manual
diff and a confidence statement. Record compiler settings: deployed runtime size can differ from a
local build when optimization/viaIR settings differ, but source text should still match.

## 3. Git history and version identification

```
git fetch --unshallow            # if shallow
git log --oneline -- <source files>
git show <commit>:<file> | grep -oE 'V[0-9]+ \('
git diff <old-commit> <new-commit> -- <source files>
```
Identify which commit corresponds to the deployed version. If the project labels versions in comments
or a deploy script, use those labels plus source equality. Record the exact commits.

## 4. Fixes and propagation

For each documented past finding or fix:
- identify the commit that introduced it;
- read the diff, including comments that reference the finding;
- verify the fix is present in the deployed source;
- check **every dependent execution path** that relied on the old behavior.

Common incomplete-propagation patterns:
- one function switches to a safer value (e.g. unfloored threshold) while another still uses the old one;
- a zero/empty case is handled in one branch but not another;
- a rounding change is applied to accounting writes but not to view/read paths;
- a new entry point (e.g. third-party repayment) calls an old internal helper whose guards were designed
  for a different caller.

Write a table: finding → fix commit → paths changed → paths that should have changed → status.

## 5. Proxy, implementation, and storage

For proxy patterns:
- read the implementation slot and beacon slot (EIP-1967 / beacon proxies);
- confirm the implementation address and that it is a contract;
- check admin/owner slots;
- compare storage layouts across upgrades (append-only gaps, no reordering);
- check initializer/constructor: can it be re-run? Are there unprotected initializers?

## 6. Bytecode-level checks when source is unavailable

- Compare deployed runtime bytecode with a local build under matched compiler settings.
- Use selectors to confirm expected functions exist; use disassembly to confirm critical branches
  (e.g. a guard present in source) when behavior is disputed.
- Use read-only `eth_call` state probes; do not attempt state-changing calls on production.

## 7. Limitations to record

- Explorer may hide metadata or return the wrong file.
- A source match does not prove the deployed bytecode was compiled from that source unless compiler
  settings also match.
- Some chains/RPCs cannot be forked locally (e.g. nonstandard header fields, blob-gas issues). State
  the limitation and use read-only live queries + local re-deployment instead.

## Output template

```
Contract: <name> @ <address> on <chain>
Explorer verified: yes/no; compiler: <version>; settings: <...>
Source file compared: <path>
Whitespace-normalized match: yes/no; confidence: high/medium/low
Deployed version/commit: <hash> (<label>)
Known fixes verified: <list>
Incomplete propagation: <none | details>
Proxy: <pattern, implementation, beacon, admin>
Limitations: <...>
```
