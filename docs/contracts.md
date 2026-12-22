# Day 15 Contracts

## Rule 0: deterministic safety rules
- Empty or whitespace-only model output => route=unknown, needs_human=true, error.code=EMPTY_MODEL_RESPONSE.
- route=unknown => needs_human=true.
- confidence below EXISTING_DAY14_THRESHOLD => route=unknown, needs_human=true.
- Finance answer not grounded in docs => needs_human=true.
- Tool failure, timeout, or invalid tool output => needs_human=true.
- The model must never override these rules.

## Supervisor input
```json
{
  "request_id": "req_day15_001",
  "idempotency_key": "day15-intake-001",
  "channel": "webhook",
  "language": "en",
  "message": "What is the registration fee?",
  "user": {
    "name": "Test User",
    "email": "test@example.com",
    "phone": "+9715XXXXXXXX"
  },
  "metadata": {
    "source": "day15_contract_test",
    "received_at": "2026-12-21T20:00:00+04:00"
  }
}
```

Field rules:
- request_id: required, string, unique per caller request, used in audit logs.
- idempotency_key: required for intake and dispatch, same key on retry, never generate a new key on retry.
- channel: required, string, generic source name only.
- language: required, one of en, ar, auto.
- message: required, string, trimmed length must be greater than 0.
- user.email: required only for intake and dispatch.
- user.phone: optional, never publish a real personal number in tests or screenshots.
- metadata.source: required, string, identifies the test or caller system.

## Supervisor output
```json
{
  "request_id": "req_day15_001",
  "route": "finance_rag",
  "confidence": 0.92,
  "needs_human": false,
  "reason": "Question asks about a finance fee covered by docs."
}
```

Field rules:
- route: required, one of intake, finance_rag, dispatch, unknown.
- confidence: required, number, minimum 0, maximum 1.
- needs_human: required, boolean, then corrected by deterministic safety rules.
- reason: required, short string, no prompt text, no credentials, no personal data.

## Unified branch output envelope
```json
{
  "request_id": "req_day15_001",
  "route": "finance_rag",
  "confidence": 0.92,
  "needs_human": false,
  "status": "ok",
  "answer": "Registration fee is 4% + 580.",
  "data": {},
  "error": null
}
```

Field rules:
- status: required, one of ok, needs_human, error.
- answer: required string. Empty answer with status=ok is forbidden.
- data: required object, branch-specific fields go here.
- error: null on success, otherwise an object with code, message, retryable.

## Branch data examples

Intake data:
```json
{
  "lead_id": "lead_example_id",
  "is_new": true
}
```

Duplicate intake data:
```json
{
  "lead_id": "lead_example_id",
  "is_new": false
}
```

Finance grounded data:
```json
{
  "grounded": true,
  "not_in_docs": false,
  "source_count": 2
}
```

Finance not-in-docs data:
```json
{
  "grounded": false,
  "not_in_docs": true,
  "source_count": 0
}
```

Dispatch data:
```json
{
  "crm_contact_created_or_found": true,
  "crm_deal_created_or_found": true,
  "qualification": "Buyer"
}
```

Unknown data:
```json
{
  "clarifying_question": "Do you want finance information, lead intake, or dispatch?"
}
```

## Error codes
| Code | Meaning | Retryable | needs_human |
|---|---|---|---|
| INVALID_INPUT | Missing or invalid caller field | false | true |
| EMPTY_MODEL_RESPONSE | Model returned empty or whitespace output | false | true |
| LOW_CONFIDENCE | Confidence below existing Day 14 threshold | false | true |
| AMBIGUOUS_ROUTE | Two routes are equally plausible | false | true |
| NOT_IN_DOCS | Finance docs do not contain the answer | false | true |
| TOOL_FAILED | A tool or branch failed safely | depends | true |
| TOOL_TIMEOUT | Branch exceeded its allowed time | depends | true |
| INVALID_TOOL_OUTPUT | Tool returned invalid JSON or invalid shape | false | true |
| DUPLICATE_REQUEST | Same idempotency_key already processed | false | false |
| UNAUTHORIZED_MCP | MCP caller failed authentication | false | true |

## Validation rules
1. Reject missing request_id, language, or message as INVALID_INPUT.
2. Reject empty or whitespace-only message as INVALID_INPUT.
3. Reject route outside intake, finance_rag, dispatch, unknown as INVALID_TOOL_OUTPUT.
4. Reject confidence below 0 or above 1 as INVALID_TOOL_OUTPUT.
5. Reject missing needs_human as INVALID_TOOL_OUTPUT, then return unknown plus needs_human=true.
6. Reject empty answer with status=ok as EMPTY_MODEL_RESPONSE.
7. Force needs_human=true for unknown, low confidence, not-in-docs, tool failure, timeout, and invalid output.
8. Duplicate intake must return is_new=false and must not create a second lead or CRM deal.

## Retry-safe vs human-review matrix
| Operation | Retry allowed | Condition | Human review |
|---|---|---|---|
| Supervisor classification | One bounded retry maximum | Only for transient failure, not quota exhaustion | Yes if second attempt fails or is empty |
| Finance retrieval and answer | One bounded retry maximum | Read-only operation, same request_id | Yes if not grounded after retry |
| Intake insert | Yes | Same idempotency_key only | No if duplicate returns is_new=false |
| CRM dispatch | No blind retry | Check existing contact and deal first | Yes if existence cannot be proven |
| MCP list_tables | Yes | Read-only and authorized only | Yes if unauthorized |
| Invalid JSON repair by model | No Day 15 | Deterministic fallback instead | Yes |

## Invalid payload examples

Invalid input, empty message:
```json
{
  "request_id": "req_day15_bad_001",
  "idempotency_key": "day15-bad-001",
  "channel": "webhook",
  "language": "en",
  "message": "   ",
  "user": { "name": "Test User", "email": "test@example.com", "phone": "+9715XXXXXXXX" },
  "metadata": { "source": "day15_contract_test", "received_at": "2026-12-21T20:00:00+04:00" }
}
```
Expected: status=error, error.code=INVALID_INPUT, needs_human=true.

Invalid supervisor output, route outside enum:
```json
{
  "request_id": "req_day15_bad_002",
  "route": "sales",
  "confidence": 0.99,
  "needs_human": false,
  "reason": "Invalid route test."
}
```
Expected: route=unknown, status=needs_human, error.code=INVALID_TOOL_OUTPUT, needs_human=true.

Invalid supervisor output, confidence out of range:
```json
{
  "request_id": "req_day15_bad_003",
  "route": "finance_rag",
  "confidence": 1.4,
  "needs_human": false,
  "reason": "Invalid confidence test."
}
```
Expected: route=unknown, status=needs_human, error.code=INVALID_TOOL_OUTPUT, needs_human=true.

Forbidden finance output, not-in-docs but needs_human=false:
```json
{
  "request_id": "req_day15_bad_004",
  "route": "finance_rag",
  "confidence": 0.88,
  "needs_human": false,
  "status": "ok",
  "answer": "This fee is not in the finance docs.",
  "data": { "grounded": false, "not_in_docs": true, "source_count": 0 },
  "error": null
}
```
Expected after guard: status=needs_human, error.code=NOT_IN_DOCS, needs_human=true.
