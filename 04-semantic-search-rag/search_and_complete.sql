/*=============================================================================
  USE CASE 4: SEMANTIC SEARCH & RAG (Retrieval-Augmented Generation)
  
  Enterprise Value: Build a knowledge retrieval system over internal
  documents. Employees ask questions in natural language and get grounded
  answers backed by actual company documents — not hallucinations.
  
  Functions demonstrated:
    - EMBED_TEXT_768:            Generate vector embeddings for documents
    - VECTOR_COSINE_SIMILARITY: Find most relevant documents for a query
    - AI_COMPLETE:              Generate answers using retrieved context (RAG)
=============================================================================*/

USE WAREHOUSE CORTEX_DEMO_WH;
USE SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: EMBED_TEXT_768 — Generate embeddings for internal documents
  Creates a 768-dimensional vector representation for similarity search.
  Cast to VECTOR type for efficient similarity computation.
-----------------------------------------------------------------------------*/

-- Create an embeddings table for our knowledge base
CREATE OR REPLACE TABLE KNOWLEDGE_BASE_EMBEDDINGS AS
SELECT
    COMM_ID,
    SENDER,
    SUBJECT,
    BODY,
    SENT_AT,
    SNOWFLAKE.CORTEX.EMBED_TEXT_768(
        'snowflake-arctic-embed-m',
        SUBJECT || ': ' || BODY
    )::VECTOR(FLOAT, 768) AS EMBEDDING
FROM INTERNAL_COMMS;

-- Verify embeddings were created
SELECT
    COMM_ID,
    SUBJECT,
    VECTOR_DIMENSION(EMBEDDING) AS EMBEDDING_DIMENSIONS
FROM KNOWLEDGE_BASE_EMBEDDINGS
LIMIT 5;


/*-----------------------------------------------------------------------------
  STEP 2: VECTOR_COSINE_SIMILARITY — Find relevant documents for a query
  Compute cosine similarity between the query embedding and all documents.
-----------------------------------------------------------------------------*/

-- Example query: "What is our AI strategy?"
SELECT
    COMM_ID,
    SUBJECT,
    SENDER,
    SENT_AT,
    VECTOR_COSINE_SIMILARITY(
        EMBEDDING,
        SNOWFLAKE.CORTEX.EMBED_TEXT_768(
            'snowflake-arctic-embed-m',
            'What is our AI strategy and how much are we investing?'
        )::VECTOR(FLOAT, 768)
    ) AS RELEVANCE_SCORE,
    LEFT(BODY, 200) || '...' AS PREVIEW
FROM KNOWLEDGE_BASE_EMBEDDINGS
ORDER BY RELEVANCE_SCORE DESC
LIMIT 3;

-- Observation: The AI strategy memo and related documents rank highest.


-- Example query: "What happened in the March outage?"
SELECT
    COMM_ID,
    SUBJECT,
    SENDER,
    VECTOR_COSINE_SIMILARITY(
        EMBEDDING,
        SNOWFLAKE.CORTEX.EMBED_TEXT_768(
            'snowflake-arctic-embed-m',
            'What was the root cause of the production outage?'
        )::VECTOR(FLOAT, 768)
    ) AS RELEVANCE_SCORE,
    LEFT(BODY, 200) || '...' AS PREVIEW
FROM KNOWLEDGE_BASE_EMBEDDINGS
ORDER BY RELEVANCE_SCORE DESC
LIMIT 3;


/*-----------------------------------------------------------------------------
  STEP 3: RAG PATTERN — Retrieve context, then generate grounded answer
  This is the core RAG (Retrieval-Augmented Generation) pattern.
-----------------------------------------------------------------------------*/

-- Question: What is our company's AI strategy?
WITH RELEVANT_DOCS AS (
    SELECT
        SUBJECT,
        BODY,
        VECTOR_COSINE_SIMILARITY(
            EMBEDDING,
            SNOWFLAKE.CORTEX.EMBED_TEXT_768(
                'snowflake-arctic-embed-m',
                'What is our company AI strategy and what are the key investment areas?'
            )::VECTOR(FLOAT, 768)
        ) AS RELEVANCE_SCORE
    FROM KNOWLEDGE_BASE_EMBEDDINGS
    ORDER BY RELEVANCE_SCORE DESC
    LIMIT 3
),
CONTEXT AS (
    SELECT LISTAGG('--- Document: ' || SUBJECT || ' --- ' || BODY, ' | ') AS COMBINED_CONTEXT
    FROM RELEVANT_DOCS
)
SELECT
    SNOWFLAKE.CORTEX.AI_COMPLETE(
        'mistral-large2',
        'You are a helpful internal company assistant. Answer the question based ONLY on the provided context documents. If the information is not in the context, say so. Be specific and cite which document your answer comes from.\n\nCONTEXT:\n' || COMBINED_CONTEXT
        || '\n\nQUESTION: What is our company AI strategy and what are the key investment areas?\nANSWER:'
    ) AS RAG_ANSWER
FROM CONTEXT;


/*-----------------------------------------------------------------------------
  STEP 4: RAG with source attribution
  Enhanced version that returns the answer WITH source documents cited.
-----------------------------------------------------------------------------*/
WITH RELEVANT_DOCS AS (
    SELECT
        COMM_ID,
        SUBJECT,
        SENDER,
        BODY,
        SENT_AT,
        VECTOR_COSINE_SIMILARITY(
            EMBEDDING,
            SNOWFLAKE.CORTEX.EMBED_TEXT_768(
                'snowflake-arctic-embed-m',
                'What is our current financial position and fundraising plan?'
            )::VECTOR(FLOAT, 768)
        ) AS RELEVANCE_SCORE
    FROM KNOWLEDGE_BASE_EMBEDDINGS
    ORDER BY RELEVANCE_SCORE DESC
    LIMIT 3
),
CONTEXT AS (
    SELECT LISTAGG('[Source: ' || SUBJECT || ' by ' || SENDER || '] ' || BODY, ' | ') AS COMBINED_CONTEXT
    FROM RELEVANT_DOCS
)
SELECT
    SNOWFLAKE.CORTEX.AI_COMPLETE(
        'mistral-large2',
        'You are a company knowledge assistant. Answer based ONLY on the provided sources. Cite your sources in brackets like [Source: Title].\n\nSOURCES:\n' || COMBINED_CONTEXT
        || '\n\nQUESTION: What is our current financial position and fundraising plan?'
    ) AS ANSWER
FROM CONTEXT;


/*-----------------------------------------------------------------------------
  STEP 5: Semantic similarity for finding related tickets (practical use case)
  Find tickets similar to a new incoming ticket for context.
-----------------------------------------------------------------------------*/

-- Generate embeddings for support tickets
CREATE OR REPLACE TABLE TICKET_EMBEDDINGS AS
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    PRODUCT,
    TICKET_TEXT,
    SNOWFLAKE.CORTEX.EMBED_TEXT_768(
        'snowflake-arctic-embed-m',
        TICKET_TEXT
    )::VECTOR(FLOAT, 768) AS EMBEDDING
FROM SUPPORT_TICKETS;

-- New incoming ticket: find similar past tickets
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    PRODUCT,
    VECTOR_COSINE_SIMILARITY(
        EMBEDDING,
        SNOWFLAKE.CORTEX.EMBED_TEXT_768(
            'snowflake-arctic-embed-m',
            'Our entire team of 200 people cannot log in since this morning. We have a critical client presentation in 1 hour.'
        )::VECTOR(FLOAT, 768)
    ) AS SIMILARITY_SCORE,
    LEFT(TICKET_TEXT, 150) || '...' AS TICKET_PREVIEW
FROM TICKET_EMBEDDINGS
ORDER BY SIMILARITY_SCORE DESC
LIMIT 5;

-- KEY INSIGHT: This RAG pattern is the foundation of enterprise knowledge
-- retrieval. In production, you would:
-- 1. Use Cortex Search Service (managed vector index) instead of brute-force similarity
-- 2. Refresh embeddings via Dynamic Tables or Streams + Tasks
-- 3. Combine with Cortex Agents for a conversational interface
-- That's exactly what Use Case 5 demonstrates!
