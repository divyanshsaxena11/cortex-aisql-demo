# Cortex AI SQL Services — Enterprise Use Cases Demo

## Session Title

**Building Smarter Enterprises with Snowflake Cortex AI SQL Functions, Agents & MCP**

## Abstract

This 1-hour hands-on session demonstrates how Snowflake's Cortex AI SQL functions transform raw enterprise data into actionable intelligence — without leaving SQL. We walk through five progressive use cases: from sentiment analysis and PII redaction, through multilingual summarization and semantic search (RAG), to building a fully conversational Cortex Agent accessible in Snowflake Intelligence (CoWork). Each use case builds on a shared synthetic dataset representing a realistic enterprise scenario.

---

## Prerequisites

| Requirement | Details |
|-------------|---------|
| Snowflake Account | Enterprise or Business Critical edition recommended |
| Cross-Region Inference | Must be enabled (`ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'ANY_REGION'`) |
| Role | ACCOUNTADMIN (for setup) or a role with `CORTEX_USER` database role |
| Warehouse | XS or S warehouse is sufficient for the demo |
| Region | AWS US East/West, Azure East US 2, or EU Central recommended for full function availability |

---

## Session Agenda (60 minutes)

| Time | Topic | Folder |
|------|-------|--------|
| 0:00 - 0:05 | Introduction & Architecture Overview | — |
| 0:05 - 0:10 | Environment Setup (create DB, tables, load data) | `00-setup/` |
| 0:10 - 0:20 | **Use Case 1**: Sentiment Analysis & Ticket Classification | `01-sentiment-classification/` |
| 0:20 - 0:30 | **Use Case 2**: Entity Extraction & PII Redaction | `02-entity-extraction-redaction/` |
| 0:30 - 0:40 | **Use Case 3**: Cross-Lingual Summarization & Insights | `03-summarization-translation/` |
| 0:40 - 0:50 | **Use Case 4**: Semantic Search & RAG Pattern | `04-semantic-search-rag/` |
| 0:50 - 0:58 | **Use Case 5**: Cortex Agent + Semantic View + MCP | `05-cortex-agent-mcp/` |
| 0:58 - 1:00 | Wrap-up & Q&A | — |

---

## Use Cases Overview

### 1. Sentiment Analysis & Auto-Classification
**Functions**: `AI_SENTIMENT`, `AI_CLASSIFY`, `AI_FILTER`

Automatically triage incoming support tickets by sentiment (negative/neutral/positive) and classify them into business categories (billing, technical, shipping, product). Demonstrate `AI_FILTER` to flag tickets requiring immediate escalation.

### 2. Entity Extraction & PII Redaction
**Functions**: `AI_EXTRACT`, `AI_REDACT`

Extract structured information (customer names, dates, dollar amounts, product references) from free-text tickets. Then apply `AI_REDACT` to produce privacy-compliant versions safe for analytics teams and third-party sharing.

### 3. Cross-Lingual Summarization & Trend Insights
**Functions**: `AI_SUMMARIZE_AGG`, `AI_TRANSLATE`, `AI_AGG`

Aggregate multilingual product reviews into per-product English summaries. Use `AI_AGG` to surface emerging trends and common themes across hundreds of reviews — without context window limitations.

### 4. Semantic Search & RAG (Retrieval-Augmented Generation)
**Functions**: `AI_EMBED`, `AI_SIMILARITY`, `AI_COMPLETE`

Generate vector embeddings for internal knowledge base documents. Find the most relevant documents for a user query via cosine similarity, then pass retrieved context to `AI_COMPLETE` to generate grounded answers — the foundation of enterprise RAG.

### 5. Cortex Agent + Semantic View + MCP Integration
**Functions**: `CREATE SEMANTIC VIEW`, `CREATE AGENT`, MCP Server

Build a semantic view over the support data, create a Cortex Agent that uses Cortex Analyst for structured queries, and connect it to Snowflake Intelligence (CoWork). Briefly demonstrate MCP server concepts for external tool integration.

---

## How to Run

1. Open a Snowflake Worksheet (or use Cortex Code CLI)
2. Execute `00-setup/01_create_database_and_data.sql` to create the database and load sample data
3. Run each use case script sequentially (01 through 05)
4. When done, run `teardown/cleanup.sql` to remove all demo objects

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    SNOWFLAKE CORTEX AI LAYER                      │
├─────────────┬──────────────┬──────────────┬─────────────────────┤
│ AI_SENTIMENT│ AI_CLASSIFY  │ AI_EXTRACT   │ AI_COMPLETE         │
│ AI_FILTER   │ AI_REDACT    │ AI_TRANSLATE │ AI_EMBED            │
│ AI_AGG      │AI_SUMMARIZE  │ AI_SIMILARITY│ AI_PARSE_DOCUMENT   │
├─────────────┴──────────────┴──────────────┴─────────────────────┤
│                     SEMANTIC VIEWS                                │
├──────────────────────────────────────────────────────────────────┤
│              CORTEX AGENTS (Orchestration Layer)                  │
├────────────────┬─────────────────┬───────────────────────────────┤
│ Cortex Analyst │ Cortex Search   │ MCP Servers / Custom Tools    │
├────────────────┴─────────────────┴───────────────────────────────┤
│           SNOWFLAKE INTELLIGENCE (CoWork) / Cortex Code          │
└──────────────────────────────────────────────────────────────────┘
```

---

## Dataset Summary

| Table | Rows | Description |
|-------|------|-------------|
| `SUPPORT_TICKETS` | 15 | Customer support tickets with varied issues |
| `PRODUCT_REVIEWS` | 20 | Multilingual product reviews (EN, ES, FR, DE, JA) |
| `INTERNAL_COMMS` | 10 | Internal employee emails and memos |

---

## Key Talking Points for Demo

- **No ML infrastructure needed** — all AI runs as SQL functions
- **Governed by RBAC** — same privilege model as any Snowflake object
- **No data leaves Snowflake** — models run inside the secure perimeter
- **Scales with your warehouse** — process millions of rows with standard compute
- **Composable** — chain functions together (extract → redact → summarize)
- **Enterprise-ready** — works with masking policies, row access policies, and sharing
