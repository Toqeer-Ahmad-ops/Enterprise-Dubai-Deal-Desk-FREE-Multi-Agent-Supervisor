# ✅🧠 Day15 Reliability Hardening - Multi-Agent Supervisor DXB - Enterprise Dubai Deal Desk - FREE Stack

![n8n 3.7.4](https://img.shields.io/badge/n8n-3.7.4-EA4B71?style=flat-square&logo=n8n&logoColor=white)
![Supabase pgvector](https://img.shields.io/badge/Supabase-pgvector-3FCF8E?style=flat-square&logo=supabase&logoColor=white)
![Gemini Flash Lite](https://img.shields.io/badge/Gemini-Flash_Lite-8E75B2?style=flat-square&logo=googlegemini&logoColor=white)
![MCP read only](https://img.shields.io/badge/MCP-read_only-111827?style=flat-square&logo=modelcontextprotocol&logoColor=white)
![Dispatch](https://img.shields.io/badge/HubSpot-Dispatch-FF7A59?style=flat-square&logo=hubspot&logoColor=white)
![Docker 4.99.0](https://img.shields.io/badge/Docker-4.99.0-2496ED?style=flat-square&logo=docker&logoColor=white)
![PostgreSQL pgvector](https://img.shields.io/badge/PostgreSQL-pgvector-4169E1?style=flat-square&logo=postgresql&logoColor=white)
![Multi Agent Supervisor](https://img.shields.io/badge/Multi_Agent-Supervisor-teal?style=flat-square)
![Finance RAG EN AR](https://img.shields.io/badge/Finance_RAG-EN%2FAR-blue?style=flat-square)
![Idempotency UNIQUE](https://img.shields.io/badge/Idempotency-UNIQUE-green?style=flat-square)
![Eval 40 questions](https://img.shields.io/badge/Eval-40_questions-red?style=flat-square)
![Route 39/40](https://img.shields.io/badge/Route-39%2F40-brightgreen?style=flat-square)
![Grounded 82.5%](https://img.shields.io/badge/Grounded-82.5%25-yellow?style=flat-square)
![Faithfulness 80%](https://img.shields.io/badge/Faithfulness-80%25-yellowgreen?style=flat-square)
![Passed 75%](https://img.shields.io/badge/Passed-75%25-orange?style=flat-square)
![Confidence Gate](https://img.shields.io/badge/Confidence-Gate-blue?style=flat-square)
![Human Fallback](https://img.shields.io/badge/Human-Fallback-purple?style=flat-square)
![Audit Log](https://img.shields.io/badge/Audit-Log-grey?style=flat-square)
![No Duplicate Lead](https://img.shields.io/badge/No_Duplicate-Lead-green?style=flat-square)
![FREE Stack](https://img.shields.io/badge/FREE-Stack-black?style=flat-square)
![Dubai UAE](https://img.shields.io/badge/Dubai-UAE-blue?style=flat-square)

Bounded supervisor routing with deterministic branches, finance RAG in English and Arabic, idempotent lead intake, CRM dispatch, audit logging, and a read-only MCP server proof.

> Day 15/30 of 30-Day AI Sprint | FREE Stack | Supervisor + Intake + Finance RAG + Dispatch + Unknown Fallback | Clean Frozen Eval 40Q | Route 38/40 | Grounded 87.5% | Passed 77.5% | Arabic 18/20 | Regression T1-T7 7/7

> Portfolio pilot. Not production deployed. Pilot failures, latency tail, and known defects are documented below.

![Supervisor canvas](screenshots/01-supervisor-canvas.png)

## 🛡️ Day 15 Reliability Hardening

Day 15 hardened the Day 14 multi-agent supervisor against failure modes before adding new features: ambiguous multi-intent messages, low or invalid confidence, finance questions outside docs, HubSpot tool errors, MCP unauthorized calls, MCP timeout, bounded retry, and invalid JSON.

![Day 15 supervisor architecture](screenshots/day15-supervisor-architecture-4k.png)

### Clean frozen eval - Day 15

First Day 15 eval run was discarded after an Arabic encoding defect was found. Results below are from the clean rerun only, with frozen config and human judgements.

| Metric | Clean result |
| --- | --- |
| Route accuracy | 38 / 40 |
| Grounded | 35 / 40 |
| Faithfulness | 31 / 40 |
| Passed | 31 / 40 |
| Arabic passed | 18 / 20 |
| English passed | 13 / 20 |
| Average latency | 6765 ms |
| Max latency | 18980 ms |
| Regression T1-T7 | 7 / 7 PASS |

### Failure tests proved

- Ambiguous multi-intent message routes `unknown`, confidence `0.4`, `needs_human=true`, one clarifying question, no promised callback, booking, dispatch, or fee answer.
- HubSpot tool errors are normalized, logged to audit, and routed for human follow-up instead of crashing the supervisor.
- MCP unauthorized call is rejected, authorized `list_tables` succeeds, timeout behavior is bounded.
- Retry path is bounded, invalid JSON falls back safely, finance not-in-docs answers require human follow-up.

![Day 15 MCP auth and timeout evidence](screenshots/day15-linkedin-mcp-auth-timeout-composite.png)

![Day 15 reliability composite](screenshots/day15-repo-t11-t8-reliability-composite.png)

### Day 15 evidence files

- Reliability doc: [docs/day15-reliability.md](docs/day15-reliability.md)
- Failure and regression tests: [docs/day15-failure-tests.md](docs/day15-failure-tests.md)
- Clean judgements: [eval/day15-clean-judgements.json](eval/day15-clean-judgements.json)
- Clean raw results: [eval/day15-clean-all-results.json](eval/day15-clean-all-results.json)
- Eval runner: [eval/day15-run-eval-batch-clean.ps1](eval/day15-run-eval-batch-clean.ps1)
- MCP unauthorized rejection: [screenshots/day15-mcp-unauthorized-rejected.png](screenshots/day15-mcp-unauthorized-rejected.png)

Honest limits: English passed 13 / 20, latency tail remains, portfolio pilot only, not production deployed.

---

## ✨ Features - Day 14 Upgrade (vs Day 13)

- ✅ **Bounded Supervisor - NEW Day 14** - Supervisor returns structured `route` + `confidence` only. It does not write CRM, insert leads, or answer finance questions directly.
- 🧭 **Confidence Gate - NEW Day 14** - Low confidence routing is blocked before branch execution and sent to human fallback.
- 🌐 **Finance RAG EN + AR - NEW Day 14** - 7 finance docs embedded for registration fees, payment plan, mortgage, and service charge in English and Arabic.
- 📥 **Intake + Scoring - NEW Day 14** - Lead scoring with atomic insert, idempotency key, and `is_new` flag. Same `external_ref` twice returns existing lead path.
- 📇 **CRM Dispatch - NEW Day 14** - Deterministic branch creates CRM contact first, then deal, then merges normalized output.
- 🛡️ **Unknown Fallback - NEW Day 14** - Gibberish or low confidence input routes `unknown` with `needs_human=true`.
- 🔌 **MCP Read-Only Proof - NEW Day 14** - MCP server exposes `list_tables` tool and MCP client selects it successfully.
- 📊 **Eval Harness - NEW Day 14** - 40 finance questions, 20 English and 20 Arabic, human judged for grounded and faithfulness.

## 🏗 Architecture - Day 14

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="screenshots/00-architecture-day14-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="screenshots/00-architecture-day14-light.png">
  <img alt="Day 14 Multi-Agent Supervisor architecture" src="screenshots/00-architecture-day14-dark.png">
</picture>

<details>
<summary>Mermaid architecture fallback</summary>
</details>

```mermaid
flowchart TD
    A[Webhook Lead or Finance Message] --> B[Validate Input]
    B -->|Invalid| C[Respond Invalid]
    B -->|Valid| D[Supervisor Agent]
    D --> E[Structured Route + Confidence]
    E --> F{Confidence Gate}
    F -->|Low| G[Unknown Human Fallback]
    F -->|Pass| H{Switch by Route}
    H -->|intake| I[Intake + Scoring]
    H -->|finance_rag| J[Finance RAG EN + AR]
    H -->|dispatch| K[CRM Contact + Deal]
    H -->|unknown| G
    I --> L[Merge Branch Output]
    J --> L
    K --> L
    G --> L
    L --> M[Log Audit]
    M --> N[Respond to Webhook]

    classDef primary fill:#1e293b,stroke:#3b82f6,stroke-width:2px,color:#f8fafc;
    classDef success fill:#064e3b,stroke:#10b981,stroke-width:2px,color:#ecfdf5;
    classDef alert fill:#7f1d1d,stroke:#ef4444,stroke-width:2px,color:#fef2f2;
    class B,D,E,F,H primary;
    class I,J,K,L,M,N success;
    class C,G alert;
```

## 🧭 Supervisor Routing Contract

| Route | Branch | Model role | Deterministic guard |
| --- | --- | --- | --- |
| `intake` | Intake + Scoring | Classify only | Atomic insert + idempotency key + `is_new` |
| `finance_rag` | Finance RAG | Classify only | Vector retrieval + grounded answer + fallback text |
| `dispatch` | CRM Dispatch | Classify only | Contact create, deal create, merged output |
| `unknown` | Human Fallback | Classify only | `needs_human=true` response |

Supervisor output contract:

```json
{
  "route": "intake | finance_rag | dispatch | unknown",
  "confidence": 0.0
}
```

## 💾 Supabase Persistence Layer - Day 14

| Table / Function | Purpose |
| --- | --- |
| `leads` | Lead intake rows, scoring output, idempotency protection |
| `day14_finance_docs` | Finance document chunks with embeddings |
| `match_documents` | Vector similarity search function for finance RAG |
| `generic_eval_dataset` | 40 eval questions, language, category, expected doc, expected answer |
| `generic_eval_log` | Eval execution log, route, answer, grounded, faithfulness, passed, latency |
| Audit log | One execution record before webhook response |

Finance documents embedded: 7.

| Doc key | Topic |
| --- | --- |
| `reg_fees_en` | Registration fees English |
| `reg_fees_ar` | Registration fees Arabic |
| `payment_plan_en` | Payment plan English |
| `payment_plan_ar` | Payment plan Arabic |
| `mortgage_en` | Mortgage English |
| `service_charge_en` | Service charge English |
| `service_charge_ar` | Service charge Arabic |

Finance RAG implementation notes:

- Embedding model: `models/gemini-embedding-001`
- Vector table: `day14_finance_docs`
- Retrieval function: `match_documents`
- Retrieval limit: `1`
- Include metadata: `OFF`
- Empty retrieval fallback: `Not in finance docs - needs human.`

## 🔁 Idempotency Fix - Day 14

### Bug:

Same lead sent twice can create duplicate lead rows, duplicate CRM work, and duplicate follow-up if intake only checks before insert without atomic protection.

### Fix:

```text
external_ref -> idempotency_key
Atomic insert with conflict handling
First call: is_new=true, event=ROUTED, duplicate=false
Second call: is_new=false, event=DUPLICATE, duplicate=true
Same lead id returned, no second lead row
```

> Business value: resend same lead = duplicate response, no second row, no duplicate dispatch path.

## 📊 Results - Day 14

### 🚀 Live Executions - Branch Proofs

| Test | Input | Result | Proof |
| --- | --- | --- | --- |
| T1 EN Finance | English service charge question | `finance_rag`, grounded answer | Service charge per square foot answer |
| T2 AR Finance | Arabic finance question | `finance_rag`, Arabic answer | Arabic grounded answer |
| T3 Intake | 2 bed Marina, budget 2M | `intake`, Hot 85, `is_new=true` | Lead inserted |
| T4 Unknown | Gibberish message | `unknown`, `needs_human=true` | Human fallback |
| T5 Dispatch | Dispatch test lead | `dispatch`, CRM contact + deal | Deals (1), Buyer qualification |
| T6 Invalid | Missing message | Invalid response | No agent call |
| T7 Idempotency | Same `external_ref` twice | Second `is_new=false` | No duplicate lead |

### 🌐 Finance RAG Proof - EN + AR

- Arabic finance pass: route `finance_rag`, confidence `0.9`, language `ar`, `needs_human=false`, answer includes `4%` and `580`.
- English finance regression pass: route `finance_rag`, answer includes `4%` plus `AED 580`, event `ROUTED`, duplicate `false`.
- Arabic retrieval proof: Arabic query retrieved `reg_fees_ar` first.

### 📇 CRM Dispatch Proof - Contact + Deal

- Dispatch test created CRM contact and associated deal.
- Contact page shows `Deals (1)`.
- Deal stage shows `Buyer qualification`.
- Public screenshots mask email and exclude raw CRM IDs.

## 🛠 Tech Stack - Day 14

| Technology | Version / Model | Purpose |
| --- | --- | --- |
| n8n | 2.47.4 Self-Hosted Docker | Supervisor, branches, MCP server, MCP client, embedding workflows |
| Supabase | Postgres + pgvector | Leads, finance vectors, eval dataset, eval log, audit |
| Gemini | 2.5 Flash Lite, then 3.5 Flash Lite | Supervisor routing and finance answer generation |
| Gemini Embedding | models/gemini-embedding-001 | Finance document embeddings |
| HubSpot | CRM | Contact and deal dispatch proof |
| MCP | Read-only server proof | `list_tables` tool exposure and client selection |
| Docker | 4.99.0 | Local n8n runtime |

## 📸 Screenshots - Day 14

### 1. Architecture Day 14 - Multi-Agent Supervisor

![Architecture Day 14](screenshots/01-supervisor-canvas.png)

### 2. Finance Docs - 7 Embedded Documents

![Finance docs](screenshots/02-finance-docs-7.png)

### 3. Final Eval Metrics - 40 Questions

![Final eval metrics](screenshots/03-final-eval-metrics-40.png)

### 4. MCP Client - list_tables Selected

![MCP list tables](screenshots/04-mcp-client-selected-list-tables.png)

### 5. Duplicate Gate - Same Lead Twice

![Duplicate proof](screenshots/05-duplicate-test-pass.png)

### 6. Arabic Finance RAG Pass

![Arabic RAG pass](screenshots/06-arabic-rag-pass.png)

### 7. English Finance RAG Regression Pass

![English RAG pass](screenshots/06b-english-rag-regression-pass.png)

### 8. CRM Contact + Deal Association

![CRM contact deal](screenshots/08-hubspot-contact-deal.png)

Raw screenshots with credentials, prompts, email, phone, tunnel URL, private account data, dataset UUIDs, or intermediate eval counts are excluded.

### Extra Proof Assets

- [Duplicate is_new proof](screenshots/05b-duplicate-is-new-proof.png)
- [Arabic retrieval proof](screenshots/06c-arabic-retrieval-proof.png)
- [Dispatch contact and deal response](screenshots/08b-dispatch-contact-deal-response.png)
- [Dispatch branch execution](screenshots/08c-dispatch-branch-execution.png)

## 🐛 Bugs Found and Fixed - Day 14

| # | Problem | Fix | Impact |
| --- | --- | --- | --- |
| 1 | Finance docs missing service charge and Arabic payment plan | Seeded extra 3 docs with separate scrubbed workflow | Finance RAG reached 7 docs |
| 2 | Finance retrieval returned weak or wrong chunk | Retrieval limit set to 1, metadata off, model swapped | Arabic and English finance passes stabilized |
| 3 | Duplicate lead risk on resend | Atomic insert with idempotency key and `is_new` flag | Second call returns duplicate path |
| 4 | Supervisor free quota exhausted during eval batch 4 | Supervisor model swapped after 20 of 40 questions | Eval completed to 40 logged rows |
| 5 | Exported workflows contained credential metadata and personal email expression | Scrubbed credential IDs, names, instance ID, webhook ID, version ID, email expression, CRM stage | Repo-safe workflow JSON |
| 6 | Raw screenshots exposed email, prompts, UUIDs, and intermediate counts | Selected approved proof screenshots only, masked CRM proof | Public repo and LinkedIn safe assets |

## ⚠️ Known Defects - Not Hidden

| Defect | Evidence | Impact |
| --- | --- | --- |
| Model quota can return empty successful response | Batch 4 first run returned empty route and answer with execution succeeded | Caller can receive empty object instead of `needs_human` fallback |
| Not in finance docs can return `needs_human=false` | eval-b3-05, eval-b7-01 | Human handoff flag inconsistent with answer text |
| Latency tail is high | Eval max 65237 ms, average 10832.15 ms | Not production latency ready on free models |
| Simple finance question can route unknown | eval-b7-04, confidence 0 | Supervisor classifier instability |
| Included fee question can answer indirectly | eval-b6-04 | Grounded answer, incomplete direct yes or no |
| Retrieval misses on service and included fee variants | eval-b3-05, eval-b7-01 | Finance RAG recall gap |
| Invalid tool output not live tested | Code reviewed only | Parser fallback unproven under forced bad JSON |
| Retry path not live tested | Code reviewed only | Retry and fallback loop risk unproven |
| MCP test used no authentication locally | MCP server proof was local only | Add authentication before any public exposure |
| CRM stage is placeholder in exported JSON | Scrubbed workflow uses `REPLACE_ME_STAGE` | Importer must map own CRM pipeline stage |

## 📊 Evaluation

Dataset: 40 finance questions, 20 English and 20 Arabic.
Per-question evidence: [eval/eval-40-per-question.csv](eval/eval-40-per-question.csv)

| Metric | Result |
| --- | --- |
| Logged | 40 / 40 |
| Route accuracy | 39 / 40, 97.5% |
| Grounded | 33 / 40, 82.5% |
| Faithfulness | 32 / 40, 80.0% |
| Passed | 30 / 40, 75.0% |
| Average latency | 10832.15 ms |
| Max latency | 65237 ms |

### By Language

| Language | Count | Grounded | Faithfulness | Passed | Avg latency | Max latency |
| --- | --- | --- | --- | --- | --- | --- |
| Arabic | 20 | 0.950 | 0.900 | 0.900 | 13348.00 ms | 65237 ms |
| English | 20 | 0.700 | 0.700 | 0.600 | 8316.30 ms | 30070 ms |

### By Category

| Category | Count | Grounded | Faithfulness | Passed | Avg latency | Max latency |
| --- | --- | --- | --- | --- | --- | --- |
| DLD fee | 13 | 0.846 | 0.846 | 0.769 | 14864.23 ms | 65237 ms |
| Payment plan | 14 | 0.714 | 0.643 | 0.643 | 8263.21 ms | 18929 ms |
| Service charge | 13 | 0.923 | 0.923 | 0.846 | 9566.62 ms | 41905 ms |

### Eval Method Disclosure

- Eval ran across build iterations, not only on a frozen final system.
- Pilot failures are included in the 40 question log.
- Supervisor model changed after 20 of 40 questions due to free quota limit.
- First 20 used Gemini 2.5 Flash Lite for supervisor routing.
- Remaining 20 used Gemini 3.5 Flash Lite for supervisor routing.
- One dataset expected answer was corrected before its batch run: `eval-b6-02`.
- Grounded and faithfulness were human judged.
- Substring expected-answer checks were used as a signal, not as the only judge.

### Eval Targets vs Actual

| Target | Actual | Result |
| --- | --- | --- |
| Average latency under 4000 ms | 10832.15 ms | TARGET MISSED |
| Grounded at least 85% | 82.5% | TARGET MISSED |
| Duplicate prevention 100% in T7 | Second call `is_new=false` | PASS |
| Frozen system, no model swap | Supervisor swapped after 20/40 | BASELINE ONLY |

## 📋 Planned vs Delivered - Day 14

| Planned item | Status | Evidence / next step |
| --- | --- | --- |
| Supervisor normal routing | Delivered | T1-T5 branch proofs |
| Ambiguous two-route clarifying question | Not tested | Day 15 fault and ambiguity tests |
| Low-confidence unknown fallback | Delivered | T4 gibberish routed `unknown`, `needs_human=true` |
| Failed-tool routing | Not tested | Day 15 forced tool failure |
| Timeout path | Not tested | Day 15 slow-tool fault injection |
| Retry path | Not tested | Day 15 forced branch failure |
| Invalid tool output | Not tested | Day 15 malformed JSON fault injection |
| Duplicate event protection | Delivered | T7 second call `is_new=false` |
| Finance RAG EN + AR, 7 docs | Delivered | Arabic and English regression passes |
| Eval 40 questions | Delivered baseline | Model swap after 20/40 disclosed |
| Latency target under 4000 ms | Target missed | Average 10832.15 ms, max 65237 ms |
| Grounded target at least 85% | Target missed | Grounded 82.5% |
| MCP Supabase + finance_docs tools | Partial | Only `list_tables` proof delivered |
| Dashboard `get_daily_ops_metrics` | Not delivered | Day 15 |
| Demo video | Not delivered | Record after Day 15 frozen rerun |
| Pitch deck | Not delivered | Build from frozen Day 15 metrics |

## 🧪 Regression Matrix

| Test | Expected | Actual | Result |
| --- | --- | --- | --- |
| T1 EN Finance | Route `finance_rag`, grounded answer | Route `finance_rag`, service charge answer | PASS |
| T2 AR Finance | Route `finance_rag`, Arabic answer | Route `finance_rag`, Arabic grounded answer | PASS |
| T3 Intake | Route `intake`, Hot score, `is_new=true` | Route `intake`, Hot 85, `is_new=true` | PASS |
| T4 Unknown | Route `unknown`, `needs_human=true` | Route `unknown`, `needs_human=true` | PASS |
| T5 Dispatch | Route `dispatch`, CRM contact and deal created | Route `dispatch`, contact created, deal associated | PASS |
| T6 Invalid | Invalid response, no agent call | Invalid response returned | PASS |
| T7 Idempotency | Second call `is_new=false`, no duplicate lead | Second call `is_new=false` | PASS |
| T8 Ambiguous | Ask clarifying question, do not guess route | Not run | NOT TESTED |
| T9 Failed Tool | Retry once if safe, then fallback + audit | Not run | NOT TESTED |
| T10 Timeout | Fallback before caller timeout + audit | Not run | NOT TESTED |
| T11 Retry | One bounded retry, no infinite loop, no duplicate work | Not run | NOT TESTED |
| T12 Invalid Tool Output | Parser fallback to `unknown`, `needs_human=true` | Not run | NOT TESTED |

## ⚙️ Setup

1. Copy `.env.example` to `.env` and replace every `REPLACE_ME` value locally. Never commit `.env`.
2. Import workflows from `workflows/`.
3. Replace every `REPLACE_ME_CREDENTIAL` with your own credential.
4. Replace `REPLACE_ME_STAGE` with your CRM deal stage.
5. Run `sql/01-finance-docs-vector.sql`, then `sql/02-match-documents.sql`.
6. Create or map tables referenced by database nodes: `leads`, `generic_eval_dataset`, `generic_eval_log`, audit log.
7. Run `day14-embed-finance-docs.json`, then `day14-seed-finance-docs-extra-3.json`.
8. Verify finance docs with `sql/03-verify-finance-docs-7.sql`.
9. Reproduce eval metrics with `sql/04-eval-summary-queries.sql`.
10. Set webhook path and publish supervisor workflow in your own instance.
11. Keep MCP server local only unless authentication is added.
12. Do not commit tunnel URLs, API keys, service role keys, database URLs, personal email addresses, or credential names.

## 📁 Repo Structure

```text
README.md
LICENSE.md
.env.example
.gitignore
workflows/
screenshots/
  linkedin/
sql/
  01-finance-docs-vector.sql
  02-match-documents.sql
  03-verify-finance-docs-7.sql
  04-eval-summary-queries.sql
eval/
  eval-summary.md
docs/
  known-defects.md
  regression-matrix.md
```
## 🔮 What's Next - Day 15+

- Add MCP authentication before any public exposure.
- Force invalid tool output and prove parser fallback.
- Force branch failure and prove retry path.
- Fix `needs_human` consistency for not-in-docs answers.
- Reduce latency tail with model, timeout, and retrieval tuning.
- Freeze final system and rerun eval without mid-run model swap.

## 👨‍💻 Author

Toqeer Ahmad

- GitHub: https://github.com/Toqeer-Ahmad-ops
- LinkedIn: https://www.linkedin.com/in/toqeer-ahmad-498800220

## 📄 License

All rights reserved. Portfolio review only. No reuse, copying, or redistribution without written permission.

## 🔗 Related

- Day 13 Generic Approval: [https://github.com/Toqeer-Ahmad-ops/Enterprise-Dubai-Deal-Desk-FREE-Generic-Approval](https://github.com/Toqeer-Ahmad-ops/Enterprise-Dubai-Deal-Desk-FREE-Generic-Approval)
- UAE AI Sprint: https://github.com/Toqeer-Ahmad-ops/UAE-AI-Sprint
