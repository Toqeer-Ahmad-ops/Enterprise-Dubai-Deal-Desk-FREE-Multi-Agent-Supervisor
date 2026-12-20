-- Verify all 7 finance docs after embedding
select
  doc_key, -- Document key
  language, -- Document language: ar or en
  business_id, -- Business scope
  title, -- Document title
  left(content, 180) as content_preview, -- First part of document content
  embedding is not null as has_embedding -- True when embedding exists
from day14_finance_docs -- Finance docs vector table
where business_id = 'demo-biz' -- Only Day 14 demo business docs
order by language, doc_key; -- Arabic docs first, then English docs
