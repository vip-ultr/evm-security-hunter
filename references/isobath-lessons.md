# Lessons from a long negative-result investigation

These lessons are generalized from a multi-round EVM audit that produced no confirmed in-scope
finding. They are included because the **reasons** a hypothesis failed are more reusable than any
single conclusion. No protocol-specific addresses, keys, or findings are carried over.

## A. Suspicious is not exploitable

A large theoretical liquidation chunk, a price difference between venues, an unusual depth value, or
an unexpected model result is an observation, not a vulnerability. Trace the full path: attacker
action → external state → trusted input → on-chain function → state change → measurable loss. If any
link is missing, record it as an observation and move on.

## B. Verify the deployed implementation

- Repository HEAD may not be the deployed version; verify source and bytecode.
- A historical bug may already be fixed; read the fix and confirm it is deployed.
- A fix may not propagate to every path: check every function that consumed the old value.
- A mock may not represent the supported asset; confirm token/proxy/decimal/transfer behavior.
- A source-code interpretation may be wrong; check the actual execution path when behavior is disputed.

## C. Test interactions, not only isolated functions

Individual functions can be safe while a sequence is not. Build sequences across deposits, borrows,
repayments, withdrawals, liquidations, configuration changes, and multiple actors. Pay special
attention to one function writing a variable that another reads under different assumptions.

## D. Model accounting independently

For any system handling money, shares, collateral, interest, or liquidation, derive an independent
reference model from documented intent. Do not transcribe Solidity into the model — that proves only
that the code matches itself. Differential-test the model against the implementation across
boundaries, extremes, and random inputs.

## E. Prove the complete economic path

A theoretical vulnerability is not a report. Show how an ordinary attacker reaches the state, what it
costs, what breaks, who loses, and how much. If the required off-chain producer refuses the bad input,
or the honest keeper would never sign it, the on-chain path is unreachable.

## F. Separate keeper bugs from contract bugs

Classify root causes:
- off-chain data quality / keeper implementation error — usually out of scope;
- oracle feed wrong — third party;
- privileged key compromise — out of scope;
- contract accepts data it should reject — potentially in scope.

A keeper defect matters only if the deployed contract has a missing or inconsistent validation that
would have rejected the bad input. State explicitly which component is broken.

## G. Verify token and chain assumptions

Do not assume conventional ERC-20 behavior. Check decimals, proxies, transfer return values,
rebasing/index balances, fee-on-transfer, and chain-specific RPC/fork limitations. A bridged asset may
behave differently from the native asset whose price is used to value it.

## H. Avoid replica and harness false positives

- A "balance changed without Transfer events" can be a malformed log topic filter; verify by summing
  correct indexed logs and comparing with `balanceOf` deltas.
- A guard suspected of allowing an unsafe withdrawal was actually fail-closed; the test's replica had
  inverted the condition. Direct probes settled it.
- Confirm the test deploys current source (`--force --no-cache`); stale artifacts can make behavior
  contradict source.
- Heavy loops may need a large `--gas-limit`; OutOfGas is a harness issue, not a protocol bug.
- Remove all diagnostic probes from contract source before finishing; restore to HEAD.

## I. Do not test without a question

Measure progress by: new assumptions challenged, attack paths examined, independent evidence
collected, hypotheses surviving falsification, realistic state transitions reproduced, economic impact
demonstrated. Not by test count, fuzz runs, document count, or hypothesis count. Before each campaign,
write the specific question it answers and the result that would falsify the hypothesis.

## J. Know when to stop

Stop when the engagement closes, the bounty is withdrawn, scope excludes the path, evidence cannot
establish exploitability, testing repeats exhausted hypotheses, or remaining uncertainty is not worth
the cost. Sunk time is not a reason to continue. Preserve negative results and the reasoning; a
negative result is a valid research outcome.

## Reusable checklist derived from the above

Before claiming a finding, ask:
1. Is this an observation or a proven state transition?
2. Is the deployed source verified, and did fixes propagate?
3. Am I testing the real code path with honest units and a correct replica/probe?
4. Did I test a sequence, not just a function?
5. Does an independent model agree with the implementation?
6. Can an ordinary user reach the state, and is it profitable?
7. Is the root cause in an in-scope contract, not a keeper/third party/key?
8. Is this a duplicate by root cause?
9. Did a second path or agent try to disprove it?
10. Is the engagement still open?
