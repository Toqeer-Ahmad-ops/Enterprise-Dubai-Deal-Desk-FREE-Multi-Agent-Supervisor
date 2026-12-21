# ⚠️ Day 14 Known Defects - Not Hidden

> Portfolio pilot defect register. Evidence kept visible. Production blockers marked clearly.

## Status

Day 14 proves bounded supervisor routing, finance RAG EN + AR, idempotent intake, CRM dispatch, audit exit path, MCP read-only tool listing, and measured eval defects.

Day 14 is not production deployed.

## Severity Legend

| Severity | Meaning |
| --- | --- |
| High | Can break caller contract, human handoff, or public exposure safety |
| Medium | Can reduce answer quality, routing reliability, or operational confidence |
| Low | Importer friction or incomplete answer style |

## Defect Register

Full evidence: [docs/known-defects.md](docs/known-defects.md)

| ID | Defect | Status | Workaround | Planned fix |
| --- | --- | --- | --- | --- |
| D01 | Empty successful model response | Open | Manual rerun | Day 15 output guard |
| D02 | Not-in-docs with `needs_human=false` | Open | Manual review | Day 15 flag binding |
| D03 | MCP local proof without auth | Open before public exposure | Keep local only | Day 15 MCP auth |
| D04 | Latency tail | Target missed | None | Day 15 timeout budget + p90 |
| D05 | Simple finance question routed unknown | Open | Human fallback | Day 15 keyword guard |
| D06 | Retrieval misses on wording variants | Open | Human fallback | Day 15 retrieval tuning |
| D07 | Invalid tool output unproven | Not tested | None | Day 15 fault injection |
| D08 | Retry path unproven | Not tested | None | Day 15 forced failure |
| D09 | Included-fee answer indirect | Open | Manual review | Day 15 direct-answer eval |
| D10 | CRM stage placeholder in export | By design | Replace stage on import | Setup mapping |

## D01 - Empty Successful Response Under Quota Pressure

Severity: High

Evidence:

- Batch 4 first run returned empty route and answer.
- Execution status still succeeded.

Impact:

- Caller contract breaks.
- Empty object can look like success to downstream systems.
- Human fallback does not trigger.

Likely cause:

- Model quota or empty model response was not converted into deterministic fallback.

Fix:

- Validate supervisor output shape before confidence gate.
- If route is missing, confidence is missing, or answer is empty, return `route=unknown`, `needs_human=true`, `event=FALLBACK`.
- Log defect reason in audit record.

Acceptance test:

- Force empty supervisor output.
- Expected response contains `route=unknown`, `needs_human=true`, non-empty message, audit event `FALLBACK`.
- No empty object reaches webhook response.

## D02 - Not In Finance Docs With needs_human=false

Severity: High

Evidence:

- eval-b3-05
- eval-b7-01

Impact:

- Answer text says human help is needed.
- Machine flag says human help is not needed.
- Downstream automation can close or ignore the case incorrectly.

Likely cause:

- Finance branch fallback text and `needs_human` flag are not bound to the same condition.

Fix:

- Set `needs_human=true` whenever retrieval is empty.
- Set `needs_human=true` whenever answer contains `Not in finance docs`.
- Add final response guard before audit log.

Acceptance test:

- Ask finance question outside 7 docs.
- Expected answer contains fallback text.
- Expected `needs_human=true`.
- Expected audit event records fallback reason.

## D03 - MCP No Authentication Local Proof

Severity: High before public exposure

Evidence:

- MCP server proof was local only.
- MCP client selected `list_tables` successfully.

Impact:

- Safe as local portfolio proof.
- Unsafe if exposed through public tunnel or production URL without auth.

Fix:

- Add authentication before any public exposure.
- Keep MCP tools read-only by default.
- Add allowlist for exposed tools.
- Log MCP tool calls with caller identity.

Acceptance test:

- Unauthenticated MCP request is rejected.
- Authenticated read-only request can list allowed tools.
- Write tools are not exposed.

## D04 - Latency Tail

Severity: Medium

Evidence:

- Average latency 10832.15 ms.
- Max latency 65237 ms.
- Arabic max latency 65237 ms.
- DLD fee average latency 14864.23 ms.

Impact:

- User experience is slow.
- Webhook caller may timeout.
- Free model quota and retry behavior can widen tail.

Fix:

- Add timeout budget per branch.
- Return fallback before caller timeout.
- Track p50, p90, and p95 latency.
- Separate supervisor latency, retrieval latency, and answer latency.

Acceptance test:

- Frozen rerun reports p50, p90, p95, average, and max.
- No successful empty response after timeout.
- Timeout returns `needs_human=true` fallback.

## D05 - Simple Finance Question Routed Unknown

Severity: Medium

Evidence:

- eval-b7-04
- Confidence 0

Impact:

- Valid finance question misses finance branch.
- User receives human fallback instead of grounded answer.

Likely cause:

- Supervisor classifier instability on short or variant wording.

Fix:

- Add finance keyword guard before unknown fallback.
- Add route examples for short finance questions.
- Log supervisor raw output for failed route review.

Acceptance test:

- Rerun eval-b7-04 wording.
- Expected route is `finance_rag`.
- Confidence is above gate threshold or keyword guard routes safely.

## D06 - Retrieval Misses On Wording Variants

Severity: Medium

Evidence:

- eval-b3-05
- eval-b7-01

Impact:

- Finance RAG can miss relevant doc when user wording differs from doc wording.
- Answer becomes fallback or incomplete.

Likely cause:

- Retrieval limit 1 is strict.
- Finance docs are short and wording variants are not covered.

Fix:

- Test retrieval limit 2 or 3 with reranking guard.
- Add synonym lines to finance docs.
- Record retrieved doc key in eval log.
- Add variant questions to eval dataset.

Acceptance test:

- Service and included fee variants retrieve correct doc key.
- Grounded rate improves without faithfulness drop.
- Empty retrieval still returns `needs_human=true`.

## D07 - Invalid Tool Output Not Live Tested

Severity: Medium

Evidence:

- Code reviewed only.
- No forced bad JSON test in public proof.

Impact:

- Parser fallback may fail under real malformed model output.
- Branch routing can break silently.

Fix:

- Add fault injection test with invalid JSON.
- Add fault injection test with missing route.
- Add fault injection test with confidence as string.

Acceptance test:

- Invalid JSON returns unknown fallback.
- Missing route returns unknown fallback.
- String confidence is coerced or rejected safely.
- Audit log records parser defect.

## D08 - Retry Path Not Live Tested

Severity: Medium

Evidence:

- Code reviewed only.
- No forced branch failure proof.

Impact:

- Retry loop may duplicate work.
- Fallback may not trigger after retry exhaustion.
- CRM dispatch retry risk is higher than read-only finance retry risk.

Fix:

- Force finance branch failure and verify retry limit.
- Force CRM dispatch failure and verify no duplicate contact or deal.
- Add idempotency key to dispatch retry path.

Acceptance test:

- Retry count is bounded.
- Final failure returns `needs_human=true`.
- Duplicate CRM contact and deal are not created.

## D09 - Indirect Included Fee Answer

Severity: Low

Evidence:

- eval-b6-04

Impact:

- Answer is grounded.
- User may still not get direct yes or no.

Fix:

- Add answer instruction for included or not included questions.
- Require first sentence to answer yes, no, or not in finance docs.
- Add eval check for direct answer opening.

Acceptance test:

- Included fee question starts with direct yes or no.
- Supporting fee detail follows after direct answer.

## D10 - CRM Stage Placeholder In Exported JSON

Severity: Low

Evidence:

- Scrubbed workflow uses `REPLACE_ME_STAGE`.

Impact:

- Importer must map own CRM pipeline stage.
- Dispatch branch will fail if placeholder is not replaced.

Fix:

- Keep placeholder for public repo safety.
- Document replacement in README Setup.
- Add `.env.example` value `HUBSPOT_DEAL_STAGE=REPLACE_ME_STAGE`.

Acceptance test:

- Fresh import checklist includes stage replacement.
- Dispatch test creates contact and deal in importer CRM.

## Fixed During Build

| Fix | Evidence | Result |
| --- | --- | --- |
| Seeded extra 3 finance docs | Finance docs reached 7 | Service charge and Arabic payment plan covered |
| Retrieval limit set to 1, metadata off | Arabic and English finance passes stabilized | Cleaner grounded answers |
| Atomic insert with idempotency key | Same lead twice returned `is_new=false` | No duplicate lead row |
| Supervisor model swapped after quota limit | Eval completed to 40 logged rows | Eval finished with disclosure |
| Workflow JSON scrubbed | Credential metadata and personal email expression removed | Repo-safe exports |
| Screenshot selection filtered | Raw prompts, UUIDs, email, intermediate counts excluded | Public proof assets safer |

## Production Release Gate

Do not call this production ready until all items pass:

- [ ] Empty model response returns human fallback.
- [ ] Not in finance docs always returns `needs_human=true`.
- [ ] MCP authentication enabled before public exposure.
- [ ] Frozen eval rerun completed without model swap.
- [ ] p90 latency measured and timeout fallback proven.
- [ ] Invalid tool output fault injection passed.
- [ ] Retry path fault injection passed.
- [ ] CRM dispatch duplicate protection proven under retry.
- [ ] Retrieved doc key logged for every finance eval row.
- [ ] Secrets scan passed on workflows, screenshots, SQL, and docs.
