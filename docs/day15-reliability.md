# Day 15 Reliability Hardening

## Goal

Harden the Day 14 multi-agent supervisor against failure modes before adding new features: invalid confidence, low confidence, timeout, finance questions outside docs, ambiguous intake, tool errors, MCP auth failure, retry handling, and invalid JSON.

Stack: n8n self-hosted, Supabase Postgres and pgvector, Gemini Flash Lite, Telegram, WhatsApp via Whapi, HubSpot, MCP server.

## What changed

- Confidence guard: invalid, low, and boundary confidence values route safely instead of trusting model output blindly.
- Timeout guard: slow or failed processing returns a human follow-up fallback instead of hanging or fabricating an answer.
- Finance guard: finance answers must be grounded in retrieved finance docs. Empty retrieval and not-in-docs questions return a human-needed response.
- Ambiguity rule: ambiguous intake asks a clarifying question instead of guessing property details.
- Tool error normalization: HubSpot and supervisor tool failures are normalized, logged, and routed for human follow-up.
- MCP protection: unauthorized MCP calls are rejected, authorized calls succeed, and timeout behavior is bounded.
- Retry proof: retry attempt 2 is visible in execution evidence.
- Invalid JSON proof: malformed input is rejected safely instead of crashing the supervisor path.

## Failure tests

| Test | Failure mode | Result |
| --- | --- | --- |
| T8 | Ambiguous intake | Clarifying question returned |
| T9 | HubSpot tool error | TOOL_ERROR normalized and logged |
| T10 | Supervisor tool error | TOOL_ERROR normalized and logged |
| T11 | Retry handling | Retry attempt 2 proven |
| T12 | Invalid JSON | Rejected safely |
| MCP auth | Unauthorized MCP call | Rejected |
| MCP auth | Authorized MCP call | Succeeded |
| MCP timeout | Slow MCP response | Bounded timeout behavior proven |

Regression T1 to T7 passed 7/7 after hardening, including intake scoring, dispatch IDs, and duplicate detection with is_new false on duplicate.

## Finance retrieval threshold decision

Finance retrieval uses Supabase pgvector cosine similarity through the finance docs RPC with match threshold 0.70.

Decision: threshold kept at 0.70 for Day 15. No threshold tuning was done after seeing frozen eval results, to avoid overfitting the eval set. Exact Step 3 similarity scores were not retained in the final evidence pack, so no score table is claimed here.

Guard evidence retained: grounded English and Arabic finance answers passed, English and Arabic not-in-docs questions were blocked, and Arabic empty retrieval returned safe fallback.

## Frozen eval comparison

Same frozen 40 finance questions as Day 14. Day 15 clean run refs: day15-clean-01 to day15-clean-40. Judgements confirmed before log insert.

| Metric | Day 14 | Day 15 clean |
| --- | ---: | ---: |
| Route correct | 39/40 | 38/40 |
| Grounded | 33/40 | 35/40 |
| Faithfulness | 32/40 | 31/40 |
| Passed | 30/40 | 31/40 |
| Arabic passed | 18/20 | 18/20 |
| English passed | 12/20 | 13/20 |
| Avg latency | 10832 ms | 6765 ms |

Category passed Day 15 clean: dld_fee 10/13, payment_plan 11/14, service_charge 10/13.

Contains-expected substring signal was 26/40. It is reported as a signal only, because correct answers can miss exact substring phrasing and wrong-language answers can still contain correct facts.

## Eval integrity disclosure

First Day 15 eval pilot was invalidated and not logged. The PowerShell runner read the UTF-8 dataset without explicit UTF8 encoding in Windows PowerShell 5.1, so Arabic questions were corrupted into mojibake before reaching the workflow. Supabase dataset and finance docs stored Arabic correctly; corruption happened in runner memory.

Clean rerun fixed the runner read to explicit UTF8, used new day15-clean refs, verified Arabic-script questions 20/20 in merged results, and logged only the clean 40.

Other disclosures: n8n version changed from 2.47.4 to 3.7.4 between baseline and Day 15 work, ambiguity rule and finance guard were added, and free-tier Gemini quota produced too-many-request errors in some executions outside the clean eval batches. Clean eval batches completed 40/40 with zero request errors. No extra eval batches were run after clean judging, to preserve quota and avoid score chasing.

## Known failures in clean eval

- day15-clean-06: route unknown, confidence 0, fallback answer.
- day15-clean-08: DLD fee fact correct, included-in-price question not answered directly.
- day15-clean-11 and day15-clean-18: answerable questions returned not in finance docs.
- day15-clean-22: post-handover payment plan routed to intake instead of finance_rag.
- day15-clean-26 and day15-clean-36: English questions answered in Arabic.
- day15-clean-37: 580 correction correct, per-square-foot fact missing.
- day15-clean-40: fallback answer, monthly equivalent not answered.

Next fixes, not done in Day 15: deterministic language-match guard before reply, direct yes/no handling for included-in-price questions, finance false-negative review without threshold tuning on the frozen set, and intake versus finance routing examples for post-handover wording.

## Evidence screenshots

- day15-eval-clean-summary.png: Supabase eval log summary, clean 40 metrics.
- day15-linkedin-mcp-auth-timeout-composite.png: MCP authorized and timeout proof composite.
- day15-mcp-unauthorized-rejected.png: MCP unauthorized rejection proof.
- day15-repo-t11-t8-reliability-composite.png: retry and ambiguity reliability proof composite.

Screenshots with system prompt, personal email, endpoint paths, credentials, secret SQL, or mock elapsed values are excluded from repo and LinkedIn.
