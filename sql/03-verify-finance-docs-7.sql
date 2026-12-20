-- Day 14 finance RAG vector search function
-- Used by Supabase Vector Store retrieval

create or replace function match_documents ( -- Retrieval function name
  query_embedding vector(768), -- Query embedding, change dimension if your model output differs
  match_count int default null, -- Number of docs to return
  filter jsonb default '{}'::jsonb -- Metadata filter, example business_id and language
)
returns table ( -- Returned columns
  id bigint, -- Document row id
  content text, -- Document content
  metadata jsonb, -- Document metadata
  embedding vector(768), -- Document embedding
  similarity float -- Cosine similarity score
)
language plpgsql -- Postgres procedural language
as $$ -- Function body start
begin -- Function body begin
  return query -- Return matching rows
  select -- Select document fields
    d.id, -- Document id
    d.content, -- Document content
    d.metadata, -- Document metadata
    d.embedding, -- Document embedding
    1 - (d.embedding <=> query_embedding) as similarity -- Convert cosine distance to similarity
  from day14_finance_docs d -- Finance docs table
  where d.metadata @> filter -- Apply metadata filter
  order by d.embedding <=> query_embedding -- Closest vector first
  limit match_count; -- Limit returned docs
end; -- Function body end
$$; -- Function body close
