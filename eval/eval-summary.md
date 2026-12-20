# 📊 Day 14 Eval Summary - Finance RAG EN + AR

> Portfolio pilot eval. Human judged. Pilot failures included. Model swap disclosed.

## Status

This eval measures finance RAG routing and answer quality for Day 14 Multi-Agent Supervisor.

It does not prove production latency, public MCP security, retry behavior under forced failure, or invalid tool output handling under live fault injection.

## Dataset

| Item | Value |
| --- | --- |
| Total questions | 40 |
| English questions | 20 |
| Arabic questions | 20 |
| Finance docs embedded | 7 |
| Expected route | `finance_rag` |
| Dataset table | `generic_eval_dataset` |
| Log table | `generic_eval_log` |
| Finance docs table | `day14_finance_docs` |
| Retrieval function | `match_documents` |
| Retrieval limit | 1 |
| Include metadata | OFF |

Finance categories:

| Category | Count |
| --- | --- |
| DLD fee | 13 |
| Payment plan | 14 |
| Service charge | 13 |

## Headline Metrics

| Metric | Result | Interpretation |
| --- | --- | --- |
| Logged | 40 / 40 | Every eval question produced a log row |
| Route accuracy | 39 / 40, 97.5% | Supervisor routed almost every finance question to `finance_rag` |
| Grounded | 33 / 40, 82.5% | Most answers were supported by retrieved finance docs |
| Faithfulness | 32 / 40, 80.0% | Most answers stayed faithful to source content |
| Passed | 30 / 40, 75.0% | Three quarters passed full human judgement |
| Average latency | 10832.15 ms | Free model latency is visible |
| Max latency | 65237 ms | Latency tail is not production ready |

Proof screenshot: [Final eval metrics](../screenshots/03-final-eval-metrics-40.png)

## By Language

| Language | Count | Grounded | Faithfulness | Passed | Avg latency | Max latency |
| --- | --- | --- | --- | --- | --- | --- |
| Arabic | 20 | 0.950 | 0.900 | 0.900 | 13348.00 ms | 65237 ms |
| English | 20 | 0.700 | 0.700 | 0.600 | 8316.30 ms | 30070 ms |

Interpretation:

- Arabic answers scored higher than English answers in this pilot.
- Arabic latency was higher on average and produced the max latency tail.
- English failures were concentrated in retrieval and answer completeness, not route accuracy.

## By Category

| Category | Count | Grounded | Faithfulness | Passed | Avg latency | Max latency |
| --- | --- | --- | --- | --- | --- | --- |
| DLD fee | 13 | 0.846 | 0.846 | 0.769 | 14864.23 ms | 65237 ms |
| Payment plan | 14 | 0.714 | 0.643 | 0.643 | 8263.21 ms | 18929 ms |
| Service charge | 13 | 0.923 | 0.923 | 0.846 | 9566.62 ms | 41905 ms |

Interpretation:

- Service charge was the strongest category after extra docs were seeded.
- Payment plan was the weakest category for faithfulness and passed rate.
- DLD fee had the highest average latency and the max latency row.

## Failure Patterns

| Pattern | Evidence | Meaning |
| --- | --- | --- |
| Retrieval miss on service and included fee variants | eval-b3-05, eval-b7-01 | Finance RAG recall gap on wording variants |
| Not in finance docs returned `needs_human=false` | eval-b3-05, eval-b7-01 | Human handoff flag inconsistent with answer text |
| Simple finance question routed unknown | eval-b7-04, confidence 0 | Supervisor classifier instability |
| Included fee answer was indirect | eval-b6-04 | Grounded answer, incomplete direct yes or no |
| Empty successful response under quota pressure | Batch 4 first run | Caller can receive empty object instead of fallback |
| Latency tail | Max 65237 ms | Free model path needs timeout and latency controls |

Full defect register: [Known defects](../docs/known-defects.md)

## Eval Method Disclosure

- Eval ran across build iterations, not only on a frozen final system.
- Pilot failures are included in the 40 question log.
- Supervisor model changed after 20 of 40 questions due to free quota limit.
- First 20 used Gemini 2.5 Flash Lite for supervisor routing.
- Remaining 20 used Gemini 3.5 Flash Lite for supervisor routing.
- One dataset expected answer was corrected before its batch run: `eval-b6-02`.
- Grounded and faithfulness were human judged.
- Substring expected-answer checks were used as a signal, not as the only judge.
- Raw dataset UUIDs, prompts, credentials, and private account data are excluded from public proof assets.

## What This Eval Proves

- Supervisor can route finance questions to `finance_rag` with high accuracy in this pilot.
- Finance RAG can answer grounded English and Arabic questions from 7 embedded docs.
- Arabic finance answers can stay grounded in this dataset.
- Eval logging can reproduce headline, language, category, and failed-row summaries.
- Known defects are visible instead of hidden behind a pass-only screenshot.

## What This Eval Does Not Prove

- Production latency readiness.
- Frozen-system performance without mid-run model swap.
- Retry behavior under forced branch failure.
- Invalid tool output handling under forced bad JSON.
- Public MCP security.
- CRM dispatch reliability under duplicate, missing field, or API failure cases.
- Finance answer quality outside the 7 embedded docs.

## Reproduce Metrics

Run:

```text
sql/04-eval-summary-queries.sql
```

Queries included:

- Overall eval metrics
- Breakdown by language
- Breakdown by category
- Failed eval rows for defect review

Finance docs verification:

```text
sql/03-verify-finance-docs-7.sql
```

## Next Eval Hardening

1. Freeze final workflow and model before rerun.
2. Rerun all 40 questions without mid-run model swap.
3. Add timeout budget and record timeout as failed, not empty success.
4. Force invalid supervisor JSON and verify fallback.
5. Force finance retrieval empty result and verify `needs_human=true`.
6. Add payment plan wording variants in English and Arabic.
7. Add included fee yes or no questions with direct answer requirement.
8. Record retrieved doc key for every eval row.
9. Add p50, p90, and p95 latency reporting.
10. Keep pilot failures in a separate historical log, not mixed into frozen rerun.
