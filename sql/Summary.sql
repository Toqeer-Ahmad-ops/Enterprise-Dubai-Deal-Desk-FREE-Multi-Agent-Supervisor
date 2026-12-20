-- Day 14 eval summary queries
-- Dataset table stores language and category
-- Log table stores route, grounded, faithfulness, passed, latency

-- Overall eval metrics
select
  count(*) as logged, -- Total logged eval rows
  sum(case when l.route = 'finance_rag' then 1 else 0 end) as route_correct, -- Correct finance route count
  avg(case when l.route = 'finance_rag' then 1 else 0 end) as route_accuracy, -- Route accuracy rate
  avg(case when l.grounded then 1 else 0 end) as grounded_rate, -- Grounded rate
  avg(case when l.faithfulness then 1 else 0 end) as faithfulness_rate, -- Faithfulness rate
  avg(case when l.passed then 1 else 0 end) as passed_rate, -- Passed rate
  avg(l.latency_ms) as avg_latency_ms, -- Average latency
  max(l.latency_ms) as max_latency_ms -- Max latency
from generic_eval_log l -- Eval log table
join generic_eval_dataset d on d.question = l.question; -- Join dataset by exact question

-- Eval breakdown by language
select
  d.language, -- Eval language
  count(*) as total, -- Rows per language
  avg(case when l.grounded then 1 else 0 end) as grounded_rate, -- Grounded rate
  avg(case when l.faithfulness then 1 else 0 end) as faithfulness_rate, -- Faithfulness rate
  avg(case when l.passed then 1 else 0 end) as passed_rate, -- Passed rate
  avg(l.latency_ms) as avg_latency_ms, -- Average latency
  max(l.latency_ms) as max_latency_ms -- Max latency
from generic_eval_log l -- Eval log table
join generic_eval_dataset d on d.question = l.question -- Join dataset by exact question
group by d.language -- Group by Arabic and English
order by d.language; -- Sort language

-- Eval breakdown by category
select
  d.category, -- Eval category
  count(*) as total, -- Rows per category
  avg(case when l.grounded then 1 else 0 end) as grounded_rate, -- Grounded rate
  avg(case when l.faithfulness then 1 else 0 end) as faithfulness_rate, -- Faithfulness rate
  avg(case when l.passed then 1 else 0 end) as passed_rate, -- Passed rate
  avg(l.latency_ms) as avg_latency_ms, -- Average latency
  max(l.latency_ms) as max_latency_ms -- Max latency
from generic_eval_log l -- Eval log table
join generic_eval_dataset d on d.question = l.question -- Join dataset by exact question
group by d.category -- Group by finance category
order by d.category; -- Sort category

-- Failed eval rows for defect review
select
  d.language, -- Eval language
  d.category, -- Eval category
  l.question, -- Eval question
  l.route, -- Actual route
  l.grounded, -- Grounded judgement
  l.faithfulness, -- Faithfulness judgement
  l.passed, -- Passed judgement
  l.latency_ms -- Latency in milliseconds
from generic_eval_log l -- Eval log table
join generic_eval_dataset d on d.question = l.question -- Join dataset by exact question
where l.passed = false -- Failed rows only
order by d.language, d.category, l.question; -- Stable review order
