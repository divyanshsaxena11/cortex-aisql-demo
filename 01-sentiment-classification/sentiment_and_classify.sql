/*=============================================================================
  USE CASE 1: SENTIMENT ANALYSIS & AUTO-CLASSIFICATION
  
  Enterprise Value: Automatically triage incoming support tickets by urgency
  and category — eliminating manual review and accelerating response times.
  
  Functions demonstrated:
    - SENTIMENT:     Score ticket sentiment (-1 to 1)
    - AI_CLASSIFY:   Categorize tickets into business topics
    - AI_FILTER:     Boolean filtering for escalation triggers
=============================================================================*/

USE WAREHOUSE CORTEX_DEMO_WH;
USE SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: SENTIMENT — Score every ticket
  Returns a float from -1 (very negative) to +1 (very positive)
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    PRODUCT,
    SNOWFLAKE.CORTEX.SENTIMENT(TICKET_TEXT) AS SENTIMENT_SCORE,
    LEFT(TICKET_TEXT, 100) AS TICKET_PREVIEW
FROM SUPPORT_TICKETS
ORDER BY SENTIMENT_SCORE ASC;

-- Observation: Negative tickets (billing disputes, outages, security) rank lowest.
-- Positive tickets (praise, successful onboarding) rank highest.


/*-----------------------------------------------------------------------------
  STEP 2: AI_CLASSIFY — Categorize tickets into business topics
  The model assigns each ticket to the most relevant category.
  Returns JSON with a "labels" array.
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    SNOWFLAKE.CORTEX.AI_CLASSIFY(
        TICKET_TEXT,
        ['Billing & Payments', 'Technical Issue', 'Account Access',
         'Feature Request', 'Security', 'Sales & Pricing', 'General Feedback']
    ):labels[0]::STRING AS CATEGORY,
    PRODUCT
FROM SUPPORT_TICKETS
ORDER BY TICKET_ID;

-- Observation: Tickets are accurately classified even when they span multiple topics.
-- The model considers the primary intent of the message.


/*-----------------------------------------------------------------------------
  STEP 3: AI_FILTER — Flag tickets that need immediate escalation
  Returns TRUE/FALSE based on natural language criteria.
  Uses PROMPT() to template the instruction with the ticket text.
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    PRODUCT,
    SNOWFLAKE.CORTEX.AI_FILTER(
        PROMPT('The customer is threatening to cancel, take legal action, or escalate to management. The issue affects many users or has a tight deadline: {0}', TICKET_TEXT)
    ) AS NEEDS_ESCALATION
FROM SUPPORT_TICKETS
ORDER BY NEEDS_ESCALATION DESC, TICKET_ID;

-- Observation: P1 outages, legal threats, and financial disputes are correctly flagged.


/*-----------------------------------------------------------------------------
  STEP 4: COMBINED — Build a complete triage dashboard in one query
  Combines sentiment + classification + escalation flag.
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    PRODUCT,
    CREATED_AT,
    SNOWFLAKE.CORTEX.SENTIMENT(TICKET_TEXT) AS SENTIMENT_SCORE,
    CASE
        WHEN SNOWFLAKE.CORTEX.SENTIMENT(TICKET_TEXT) < -0.3 THEN 'NEGATIVE'
        WHEN SNOWFLAKE.CORTEX.SENTIMENT(TICKET_TEXT) > 0.3 THEN 'POSITIVE'
        ELSE 'NEUTRAL'
    END AS SENTIMENT_LABEL,
    SNOWFLAKE.CORTEX.AI_CLASSIFY(
        TICKET_TEXT,
        ['Billing & Payments', 'Technical Issue', 'Account Access',
         'Feature Request', 'Security', 'Sales & Pricing', 'General Feedback']
    ):labels[0]::STRING AS CATEGORY,
    SNOWFLAKE.CORTEX.AI_FILTER(
        PROMPT('The customer is threatening to cancel, take legal action, or escalate. The issue is urgent or affects multiple users: {0}', TICKET_TEXT)
    ) AS ESCALATE
FROM SUPPORT_TICKETS
ORDER BY ESCALATE DESC, SENTIMENT_SCORE ASC;

-- KEY INSIGHT: With 3 function calls, we've built an automated triage system
-- that would traditionally require a trained ML model, custom logic, and
-- manual review processes.


/*-----------------------------------------------------------------------------
  STEP 5: Create a materialized triage view (for production use)
  In production, you'd materialize this as a Dynamic Table or scheduled task.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE VIEW TICKET_TRIAGE AS
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    CUSTOMER_EMAIL,
    PRODUCT,
    CREATED_AT,
    SNOWFLAKE.CORTEX.SENTIMENT(TICKET_TEXT) AS SENTIMENT_SCORE,
    SNOWFLAKE.CORTEX.AI_CLASSIFY(
        TICKET_TEXT,
        ['Billing & Payments', 'Technical Issue', 'Account Access',
         'Feature Request', 'Security', 'Sales & Pricing', 'General Feedback']
    ):labels[0]::STRING AS CATEGORY,
    SNOWFLAKE.CORTEX.AI_FILTER(
        PROMPT('The customer is threatening to cancel, take legal action, or escalate. Urgent or multi-user impact: {0}', TICKET_TEXT)
    ) AS ESCALATE,
    TICKET_TEXT
FROM SUPPORT_TICKETS;

-- Query the triage view
SELECT * FROM TICKET_TRIAGE WHERE ESCALATE = TRUE ORDER BY SENTIMENT_SCORE;
