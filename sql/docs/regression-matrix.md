## Regression Matrix

| Test | Input | Expected | Actual | Result |
| --- | --- | --- | --- | --- |
| T1 EN Finance | English service charge question | Route finance_rag, grounded answer | Route finance_rag, service charge per square foot answer | PASS |
| T2 AR Finance | Arabic finance question | Route finance_rag, Arabic answer | Route finance_rag, Arabic grounded answer | PASS |
| T3 Intake | 2 bed Marina, budget 2M | Route intake, Hot score, is_new true | Route intake, Hot 85, is_new true | PASS |
| T4 Unknown | Gibberish message | Route unknown, needs_human true | Route unknown, needs_human true | PASS |
| T5 Dispatch | Dispatch test lead | Route dispatch, CRM contact and deal created | Route dispatch, CRM contact created, deal associated | PASS |
| T6 Invalid | Missing message | Invalid response, no agent call | Invalid response returned | PASS |
| T7 Idempotency | Same external_ref twice | Second call is_new false, no duplicate lead | Second call is_new false | PASS |

## Known Defects

| Defect | Evidence | Impact |
| --- | --- | --- |
| Model quota returns empty successful response | Batch 4 first run, route and answer empty, execution Succeeded | Caller receives empty object instead of needs_human fallback |
| Not in finance docs can return needs_human false | eval-b3-05, eval-b7-01 | Human handoff flag inconsistent with answer text |
| Latency tail is high | Eval max 65237 ms, avg 10832.15 ms | Not production latency ready on free models |
| Simple finance question can route unknown | eval-b7-04, confidence 0 | Supervisor classifier instability |
| Included fee question can answer indirectly | eval-b6-04 | Grounded answer, incomplete direct yes or no |
| Retrieval misses on service and included fee variants | eval-b3-05, eval-b7-01 | Finance RAG recall gap |
| Invalid tool output not live tested | Code reviewed only | Parser fallback unproven under forced bad JSON |
| Retry path not live tested | Code reviewed only | Retry and fallback loop risk unproven |
| Eval ran across build iterations | Pilot failures included, Supervisor model changed after 20 of 40 | Metrics are build log, not frozen final system benchmark |
| Dataset correction during eval | eval-b6-02 expected changed before run | Disclosed correction, substring judging brittle |
