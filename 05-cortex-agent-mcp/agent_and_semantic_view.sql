/*=============================================================================
  USE CASE 5: CORTEX AGENT + SEMANTIC VIEW + MCP INTEGRATION
  
  Enterprise Value: Build a conversational AI agent that business users
  can interact with in Snowflake Intelligence (CoWork) to ask natural
  language questions over structured data. Extend with MCP for external tools.
  
  Components demonstrated:
    - CREATE SEMANTIC VIEW:  Define business semantics over support data
    - CREATE AGENT:          Build a Cortex Agent with Analyst tool
    - CREATE MCP SERVER:     Expose tools to external MCP clients
=============================================================================*/

USE WAREHOUSE CORTEX_DEMO_WH;
USE SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: CREATE SEMANTIC VIEW — Define business semantics
  This bridges the gap between how business users think about data
  and how it's stored in database tables.
  Uses SQL syntax with TABLES, FACTS, DIMENSIONS, METRICS clauses.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE SEMANTIC VIEW SUPPORT_ANALYTICS_SV

  TABLES (
    tickets AS CORTEX_AISQL_DEMO.ENTERPRISE.SUPPORT_TICKETS
      PRIMARY KEY (TICKET_ID)
      WITH SYNONYMS ('support tickets', 'customer tickets')
      COMMENT = 'Customer support tickets with issue details',
    reviews AS CORTEX_AISQL_DEMO.ENTERPRISE.PRODUCT_REVIEWS
      PRIMARY KEY (REVIEW_ID)
      WITH SYNONYMS ('product reviews', 'customer reviews')
      COMMENT = 'Product reviews from customers in multiple languages'
  )

  FACTS (
    tickets.ticket_text AS TICKET_TEXT
      COMMENT = 'Full text content of the support ticket',
    reviews.rating AS RATING
      COMMENT = 'Rating given by reviewer (1-5 stars)',
    reviews.review_text AS REVIEW_TEXT
      COMMENT = 'Full text of the review'
  )

  DIMENSIONS (
    tickets.customer_name AS CUSTOMER_NAME
      COMMENT = 'Full name of the customer who submitted the ticket',
    tickets.customer_email AS CUSTOMER_EMAIL
      COMMENT = 'Email address of the customer',
    tickets.product AS PRODUCT
      WITH SYNONYMS ('product name', 'software', 'application')
      COMMENT = 'The product the ticket is about',
    tickets.created_date AS CREATED_AT
      COMMENT = 'Date and time the ticket was submitted',
    reviews.product_name AS PRODUCT_NAME
      WITH SYNONYMS ('reviewed product')
      COMMENT = 'Name of the product being reviewed',
    reviews.review_language AS LANGUAGE
      WITH SYNONYMS ('language', 'locale')
      COMMENT = 'Language of the review (EN, ES, FR, DE, JA)',
    reviews.reviewer_name AS REVIEWER_NAME
      COMMENT = 'Username or name of the reviewer',
    reviews.review_date AS REVIEW_DATE
      COMMENT = 'Date the review was submitted'
  )

  METRICS (
    tickets.total_tickets AS COUNT(TICKET_ID)
      WITH SYNONYMS ('ticket count', 'number of tickets')
      COMMENT = 'Total number of support tickets',
    reviews.average_rating AS AVG(RATING)
      WITH SYNONYMS ('avg rating', 'mean score')
      COMMENT = 'Average star rating across reviews',
    reviews.total_reviews AS COUNT(REVIEW_ID)
      WITH SYNONYMS ('review count', 'number of reviews')
      COMMENT = 'Total number of reviews'
  )

  COMMENT = 'Semantic view for customer support analytics - enables natural language queries';

-- Verify the semantic view was created
SHOW SEMANTIC VIEWS IN SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;
DESC SEMANTIC VIEW SUPPORT_ANALYTICS_SV;


/*-----------------------------------------------------------------------------
  STEP 2: CREATE CORTEX AGENT — Conversational interface over the data
  The agent uses Cortex Analyst (via the semantic view) to answer questions.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE AGENT SUPPORT_INSIGHTS_AGENT
  FROM SPECIFICATION $$
models:
  orchestration: auto
instructions:
  orchestration: >
    You are a customer support analytics assistant. Use the Analyst tool
    to answer questions about support tickets, product reviews, ratings,
    and customer feedback. Provide specific numbers and trends when available.
  response: >
    Be concise and data-driven. Format numbers clearly.
    When showing ticket or review data, summarize key patterns.
tools:
  - tool_spec:
      type: cortex_analyst_text_to_sql
      name: support_analyst
      description: >
        Answers questions about customer support tickets and product reviews.
        Can query ticket volumes, product ratings, review text, dates,
        and customer information.
tool_resources:
  support_analyst:
    semantic_view: CORTEX_AISQL_DEMO.ENTERPRISE.SUPPORT_ANALYTICS_SV
    execution_environment:
      type: warehouse
      warehouse: CORTEX_DEMO_WH
$$;

-- Verify the agent was created
SHOW AGENTS IN SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;


/*-----------------------------------------------------------------------------
  STEP 3: Test the agent with SQL
  Use DATA_AGENT_RUN to invoke the agent directly from SQL.
  The request body must be a $$ string literal.
-----------------------------------------------------------------------------*/

-- Ask the agent a question
SELECT TRY_PARSE_JSON(
    SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
      'CORTEX_AISQL_DEMO.ENTERPRISE.SUPPORT_INSIGHTS_AGENT',
      $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "How many support tickets do we have per product? Which product has the most issues?"}]}] }$$,
      TRUE
    )
  ):content[-1]:text::STRING AS AGENT_ANSWER;

-- Another question
SELECT TRY_PARSE_JSON(
    SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
      'CORTEX_AISQL_DEMO.ENTERPRISE.SUPPORT_INSIGHTS_AGENT',
      $${ "messages": [{"role": "user", "content": [{"type": "text", "text": "What is the average rating for each product?"}]}] }$$,
      TRUE
    )
  ):content[-1]:text::STRING AS AGENT_ANSWER;


/*-----------------------------------------------------------------------------
  STEP 4: MCP SERVER — Expose the semantic view as an MCP tool
  MCP (Model Context Protocol) allows external clients to discover and
  invoke your Snowflake tools programmatically.
-----------------------------------------------------------------------------*/

-- Create a Snowflake-managed MCP server
CREATE OR REPLACE MCP SERVER SUPPORT_MCP_SERVER
  FROM SPECIFICATION $$
tools:
  - name: "support-analytics"
    type: "CORTEX_ANALYST_MESSAGE"
    identifier: "CORTEX_AISQL_DEMO.ENTERPRISE.SUPPORT_ANALYTICS_SV"
    description: "Query customer support tickets and product review analytics using natural language"
    title: "Support Analytics"
$$;

-- Verify the MCP server
SHOW MCP SERVERS IN SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

-- Grant access (adjust role as needed)
GRANT USAGE ON MCP SERVER SUPPORT_MCP_SERVER TO ROLE ACCOUNTADMIN;

/*
  MCP SERVER ENDPOINT:
  Once created, the MCP server is accessible at:
  https://<your-account>.snowflakecomputing.com/api/v2/databases/CORTEX_AISQL_DEMO/schemas/ENTERPRISE/mcp-servers/SUPPORT_MCP_SERVER

  External MCP clients (Claude Desktop, Cortex Code, Cursor, etc.) can connect
  to this endpoint using OAuth to discover and invoke the tools.

  In Snowflake Intelligence (CoWork):
  - The agent automatically appears in the CoWork sidebar
  - Users can ask natural language questions
  - The agent routes to Cortex Analyst for SQL generation
  - Results are returned conversationally
*/


/*-----------------------------------------------------------------------------
  STEP 5: Demo in Snowflake Intelligence (CoWork)
  
  LIVE DEMO STEPS (show in Snowsight UI):
  1. Navigate to Snowflake Intelligence (CoWork) in the left sidebar
  2. The SUPPORT_INSIGHTS_AGENT should appear in available agents
  3. Ask questions like:
     - "How many tickets do we have?"
     - "Which product has the lowest rating?"
     - "Show me all negative reviews for CloudSync Pro"
     - "What are the most common issues reported?"
  4. Show how the agent generates SQL and returns structured answers
  5. Show the thread persistence (multi-turn conversation)
-----------------------------------------------------------------------------*/

-- TALKING POINTS FOR MCP DEMO:
--
-- 1. MCP is an open protocol (Model Context Protocol) that standardizes
--    how AI agents discover and invoke tools.
--
-- 2. Snowflake-managed MCP servers wrap native Snowflake objects
--    (Semantic Views, Cortex Search, UDFs, Procedures) as MCP tools.
--
-- 3. External clients connect via:
--    - Cortex Code CLI (built-in MCP support)
--    - Claude Desktop
--    - Cursor IDE
--    - Any MCP-compatible client
--
-- 4. For custom compute (ML models, external APIs), use SPCS-hosted
--    MCP servers (CREATE CUSTOM MCP SERVER) backed by containers.
--
-- 5. All governed by Snowflake RBAC — same privilege model as SQL.

-- KEY INSIGHT: In 3 SQL statements (CREATE SEMANTIC VIEW, CREATE AGENT,
-- CREATE MCP SERVER), we've built a full conversational analytics system
-- that's accessible in Snowflake Intelligence AND to external AI tools.
