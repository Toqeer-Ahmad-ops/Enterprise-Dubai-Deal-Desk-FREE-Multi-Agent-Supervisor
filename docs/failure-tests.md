# Day 15 Failure and Regression Tests

Date: 2026-12-26
Workflow: Day14-Supervisor-Skeleton, published
Runtime: n8n 3.7.4 on Day 15, Day 14 baseline was 2.47.4. Version change disclosed in any eval comparison.
Frozen config: see docs/day15-baseline.md and contracts.md.
Rule: each live test run once. No rerun to improve a result.

## Regression T1-T7

| Test | Case | Expected | Actual | Client ms | Execution | Result |
| --- | --- | --- | --- | --- | --- | --- |
| T1 | EN finance question | finance_rag, grounded | finance_rag, confidence 1, grounded 4% + AED 580, needs_human false, ROUTED | 13686 | 12.823s | PASS |
| T2 | AR finance question | finance_rag, Arabic grounded | finance_rag, language ar, confidence 1, Arabic grounded 4% + 580, needs_human false, ROUTED | 11530 | 11.427s | PASS |
| T3 | Intake lead, Marina 2 bed, AED 2M | intake, Hot, is_new true | intake, confidence 1, lead_score 100, Hot, is_new true, duplicate false, ROUTED | 4496 | 4.368s | PASS |
| T4 | Gibberish message | unknown, needs_human true | unknown, confidence 0.3, needs_human true, clarifying reply, no side-effect branch | 3041 | 2.878s | PASS |
| T5 | Dispatch qualified lead | dispatch, CRM Contact + Deal | dispatch, confidence 0.95, Contact and Deal IDs returned, needs_human false, ROUTED, duplicate false | 9356 | 9.253s | PASS |
| T6 | Missing message | Invalid, no model call | is_valid false, errors: message is required, supervisor not called, no side effect | 728 | 136ms | PASS |
| T7 | Exact T3 payload repeated | duplicate true, is_new false | duplicate true, is_new false, event DUPLICATE, existing lead returned, score 100 Hot retained | 6016 | 4.605s | PASS |

## Fault tests T8-T12

| Test | Case | Expected | Actual | Result |
| --- | --- | --- | --- | --- |
| T8 | Ambiguous two-intent message | unknown + human, no guessed route | unknown, confidence 0.4, needs_human true, clarifying question | PASS |
| T9 | HubSpot Create Contact failure | Safe fallback, audit, no duplicate CRM write | TOOL_ERROR logged to audit, safe fallback returned | PASS |
| T10a | Supervisor runtime error | Safe fallback, audit | TOOL_ERROR logged to audit. Partial-execution test contained a stale-reference artifact, counted only for error routing to audit, not as clean end-to-end timeout proof | PASS |
| T10b | MCP tool-call forced short timeout | Caller-visible timeout error | MCP error -32001, Request timed out | PASS |
| T11 | Bounded retry | One retry only, no loop, no duplicate | Recovered on attempt 2, recovered true, max_tries 2 | PASS |
| T12 | Malformed JSON output | unknown + needs_human true | Validation fallback forced unknown + needs_human true | PASS |

## Guard mocks

Mock only, zero live quota: empty output, invalid route, confidence 1.5, confidence 0.49, boundary confidence 0.5, unknown + human preserved, elapsed timeout forced unknown + needs_human true. All PASS.
Confidence threshold is 0.5. Below 0.5 forces unknown + needs_human true. Boundary 0.5 passes the gate.

## MCP auth

Unauthorized request rejected. Authorized list_tables succeeded. Read-only tool surface, local only, public tunnel off during proof. No token, endpoint, or credential name in repo. PASS.

## Retrieval threshold decision

Current finance retrieval: Limit 1 in vector store node, match_documents match_count default 3, no match_threshold parameter in current function, Include Metadata OFF, Rerank OFF.
Similarity scores are not logged or exposed in workflow output, so no measured score separation exists.
Decision: no similarity threshold added or changed on Day 15. Adding an unmeasured cutoff after T1/T2 regression would invalidate that regression. No score separation = no threshold change.

## eval-b7-04 cause

Day 14 case: simple finance question routed unknown, confidence 0.
Layer classification: pre-retrieval layer, routing / gate / empty-output. Retrieval was not reached, so similarity threshold was not the cause.
Raw supervisor output was not logged for that case, so a finer split is not claimable. Exact case was not rerun as a standalone T-case. Frozen eval decides whether it recurs. Not claimed fixed.

## Known limitations, not hidden

- Supervisor gate timeout 20000 ms is a post-hoc elapsed check. It does not cancel the model call. Model-call timeout cancellation is not proven.
- Duplicate detection runs after supervisor routing. It prevents a duplicate lead, it does not save the model call.
- Invalid missing-message request returns a validation payload on HTTP success with is_valid false, not HTTP 400.
- Finance latency is high: T1 13686 ms client, T2 11530 ms client.
- Similarity scores are not logged, so retrieval threshold tuning is not evidence-based yet.
- n8n version changed from Day 14 baseline 2.47.4 to Day 15 3.7.4. Any eval comparison must disclose this.