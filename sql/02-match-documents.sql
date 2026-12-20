-- Day 14 finance docs vector table
-- Reference schema for Supabase pgvector finance RAG

create extension if not exists vector; -- Enable pgvector extension

create table if not exists day14_finance_docs ( -- Finance docs table
  id bigserial primary key, -- Row id
  content text not null, -- Document text used for embedding and answer grounding
  metadata jsonb not null default '{}'::jsonb, -- Metadata written by vector store insert
  embedding vector(768), -- Embedding vector, change dimension if your model output differs
  doc_key text generated always as (metadata ->> 'doc_key') stored, -- Document key from metadata
  language text generated always as (metadata ->> 'language') stored, -- Document language from metadata
  business_id text generated always as (metadata ->> 'business_id') stored, -- Business scope from metadata
  title text generated always as (metadata ->> 'title') stored, -- Document title from metadata
  created_at timestamptz not null default now() -- Insert timestamp
);

create index if not exists day14_finance_docs_embedding_idx -- Vector search index
on day14_finance_docs using hnsw (embedding vector_cosine_ops); -- Cosine similarity index

create index if not exists day14_finance_docs_metadata_idx -- Metadata filter index
on day14_finance_docs using gin (metadata); -- Fast metadata containment filter

create index if not exists day14_finance_docs_business_language_idx -- Business and language index
on day14_finance_docs (business_id, language, doc_key); -- Fast proof and filter queries
