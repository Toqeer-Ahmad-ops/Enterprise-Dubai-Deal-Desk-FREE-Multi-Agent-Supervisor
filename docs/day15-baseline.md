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
| Workflow name | Day14-Supervisor-Skeleton |
| Workflow state at freeze | Published, loads in n8n 3.7.4 |
| n8n version Day 14 baseline | 2.47.4 self-hosted Docker |
| n8n version Day 15 build | 3.7.4 self-hosted Docker |
| Runtime change disclosure | Version changed after baseline. Eval comparison must disclose 2.47.4 to 3.7.4. |
| Supervisor model ID | gemini-3.5-flash-lite, display Gemini 3.5 Flash Lite, temperature 0.0, max tokens 500 |
| Finance branch model ID | gemini-3.5-flash-lite, display Gemini 3.5 Flash Lite, temperature 0.0, max tokens 500 |
| Intake branch model ID | NOT_APPLICABLE, deterministic branch |
| Dispatch branch model ID | NOT_APPLICABLE, deterministic branch |
| Confidence threshold | 0.5, fallback when confidence < 0.5 |
| Supervisor gate timeout | 20000 ms post-hoc elapsed check, does not cancel model call |
| Embedding model in node | models/gemini-embedding-001, warning shown, dropdown No data in n8n 3.7.4, runtime smoke test pending |
| Embedding vector dimension | vector(3072) in day14_finance_docs.embedding |
| Finance table | day14_finance_docs |
| Finance query function | match_documents(query_embedding vector, match_count integer DEFAULT 3, filter jsonb DEFAULT '{}') |
| match_threshold | NOT_USED_NO_SQL_PARAM, no similarity cutoff in SQL |
| match_count | 1 from n8n Limit, overrides SQL default 3 |
| Include Metadata | OFF |
| Rerank Results | OFF |
| Metadata filter | Empty, SQL only supports business_id filter |
| Routes | intake, finance_rag, dispatch, unknown |
| MCP state at freeze | Local only, read-only list_tables, no auth yet |

## Quota, read from AI Studio for the exact project
| Item | Value |
|---|---|
| Gemini 3.5 Flash Lite RPM | 0/15 at check |
| Gemini 3.5 Flash Lite TPM | 0/250K at check |
| Gemini 3.5 Flash Lite RPD limit | 500 |
| Gemini Embedding 1 RPM limit | 100 |
| Gemini Embedding 1 TPM limit | 30K |
| Gemini Embedding 1 RPD limit | 1000 |
| Quota reset note | RPD resets midnight Pacific time |
| Frozen 40 possible on one model | YES, with pacing under 15 RPM |
| Eval pacing rule | Sequential questions, delay between questions, no parallel burst |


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
