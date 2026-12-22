# Day 15 Freeze Baseline

## Status
- Freeze date: 2026-12-22
- Day 14 tag: v14-eval-baseline
- Tag verified on GitHub: YES, verified 2026-12-22
- Contracts file: docs/contracts.md
- Workflow edited for Day 15 yet: NO

## Pinned config, read only, do not change
| Item | Value |
|---|---|
| n8n version Day 14 baseline | 2.47.4 self-hosted Docker |
| n8n version Day 15 build | 3.7.4 self-hosted Docker |
| Runtime change disclosure | Version changed after baseline. Eval comparison must disclose 2.47.4 to 3.7.4. |
| Supervisor model ID | TO_FILL_EXACT_MODEL_ID |
| Finance branch model ID | TO_FILL_EXACT_MODEL_ID |
| Intake branch model ID | TO_FILL_OR_NOT_APPLICABLE |
| Dispatch branch model ID | TO_FILL_OR_NOT_APPLICABLE |
| Confidence threshold | TO_FILL_EXACT_NUMBER |
| match_threshold | TO_FILL_EXACT_NUMBER_OR_NOT_USED |
| match_count | TO_FILL_EXACT_NUMBER_OR_NOT_USED |
| Routes | intake, finance_rag, dispatch, unknown |
| MCP state at freeze | Local only, read-only list_tables, no auth yet |

## Quota, read from AI Studio for the exact project
| Item | Value |
|---|---|
| Supervisor model RPM | TO_FILL |
| Supervisor model TPM | TO_FILL |
| Supervisor model RPD | TO_FILL |
| Quota reset note | TO_FILL |
| Frozen 40 possible on one model | TO_FILL_YES_OR_NO_AFTER_MATH |

## Day 14 baseline metrics, copied exactly
| Metric | Baseline |
|---|---|
| Questions | 40, 20 Arabic + 20 English |
| Route accuracy | 39/40 |
| Grounded | 33/40 |
| Faithfulness | 32/40 |
| Passed | 30/40 |
| Arabic passed | 18/20 |
| English passed | 12/20 |
| Average latency ms | 10832.15 |
| Max latency ms | 65237 |
| Latency target under 4000 ms | MISSED |
| Grounded target 85 percent | MISSED |
| Disclosure | Supervisor model swapped after 20/40 due to free quota |

## Metric definitions, confirm against eval file before rerun
- Route accuracy: correct route divided by total questions.
- Grounded: answer supported by retrieved finance docs divided by total questions.
- Faithfulness: answer contains no unsupported claim divided by total questions.
- Passed: TO_CONFIRM_EXACT_PASS_RULE_FROM_EVAL_FILE
- Latency: TO_CONFIRM_START_AND_STOP_POINT_FROM_EVAL_FILE
- Do not invent a baseline p95. It was not in the Day 14 numbers above.

## Day 15 scope lock
- IN: contracts, guards, T8-T12, MCP auth proof, T1-T7, eval gate.
- OUT: FastAPI Day 16, voice Day 18, dashboard, demo video, pitch deck.
- Never expose unauthenticated MCP through a public tunnel.
