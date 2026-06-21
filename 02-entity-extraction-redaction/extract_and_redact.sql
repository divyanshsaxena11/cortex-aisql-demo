/*=============================================================================
  USE CASE 2: ENTITY EXTRACTION & PII REDACTION
  
  Enterprise Value: Extract structured information from free-text tickets
  for analytics, then produce privacy-compliant versions for sharing with
  third parties or less privileged teams.
  
  Functions demonstrated:
    - AI_EXTRACT: Pull structured fields from unstructured text
    - AI_REDACT:  Mask personally identifiable information (PII)
=============================================================================*/

USE WAREHOUSE CORTEX_DEMO_WH;
USE SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: AI_EXTRACT — Extract structured entities from ticket text
  Provide a natural language schema describing what to extract.
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    SNOWFLAKE.CORTEX.AI_EXTRACT(
        TICKET_TEXT,
        {
            'customer_name': 'Name of the customer or person mentioned',
            'email_addresses': 'Any email addresses mentioned',
            'dollar_amounts': 'Any monetary amounts mentioned',
            'order_or_reference_numbers': 'Any order IDs, ticket IDs, account IDs, or reference numbers',
            'dates_mentioned': 'Any specific dates referenced',
            'urgency_level': 'How urgent is this: critical, high, medium, or low'
        }
    ) AS EXTRACTED_ENTITIES
FROM SUPPORT_TICKETS
ORDER BY TICKET_ID;

-- Observation: The model extracts structured data from completely unstructured text,
-- handling multiple entities per field and varied formats.


/*-----------------------------------------------------------------------------
  STEP 2: AI_EXTRACT — Parse extracted results into columns
  Flatten the variant output for use in dashboards and reports.
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    EXTRACTED:response:customer_name::STRING AS EXTRACTED_NAME,
    EXTRACTED:response:email_addresses::STRING AS EXTRACTED_EMAILS,
    EXTRACTED:response:dollar_amounts::STRING AS EXTRACTED_AMOUNTS,
    EXTRACTED:response:order_or_reference_numbers::STRING AS REFERENCE_NUMBERS,
    EXTRACTED:response:dates_mentioned::STRING AS DATES_MENTIONED,
    EXTRACTED:response:urgency_level::STRING AS URGENCY
FROM (
    SELECT
        TICKET_ID,
        CUSTOMER_NAME,
        SNOWFLAKE.CORTEX.AI_EXTRACT(
            TICKET_TEXT,
            {
                'customer_name': 'Name of the customer or person mentioned',
                'email_addresses': 'Any email addresses mentioned',
                'dollar_amounts': 'Any monetary amounts mentioned',
                'order_or_reference_numbers': 'Any order IDs, ticket IDs, or reference numbers',
                'dates_mentioned': 'Any specific dates referenced',
                'urgency_level': 'critical, high, medium, or low'
            }
        ) AS EXTRACTED
    FROM SUPPORT_TICKETS
)
ORDER BY TICKET_ID;


/*-----------------------------------------------------------------------------
  STEP 3: AI_REDACT — Remove PII from ticket text
  Creates privacy-safe versions for analytics, sharing, or training data.
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    SNOWFLAKE.CORTEX.AI_REDACT(TICKET_TEXT) AS REDACTED_TEXT
FROM SUPPORT_TICKETS
ORDER BY TICKET_ID
LIMIT 5;

-- Observation: Names, emails, phone numbers, account numbers, and other PII
-- are replaced with category placeholders like [PERSON], [EMAIL], [PHONE_NUMBER]


/*-----------------------------------------------------------------------------
  STEP 4: Side-by-side comparison — Original vs Redacted
  Demonstrates the transformation clearly for the audience.
-----------------------------------------------------------------------------*/
SELECT
    TICKET_ID,
    CUSTOMER_NAME,
    LEFT(TICKET_TEXT, 100) || '...' AS ORIGINAL_PREVIEW,
    LEFT(SNOWFLAKE.CORTEX.AI_REDACT(TICKET_TEXT), 100) || '...' AS REDACTED_PREVIEW
FROM SUPPORT_TICKETS
WHERE TICKET_ID IN (1001, 1003, 1007, 1012)
ORDER BY TICKET_ID;

-- Key examples:
-- Ticket 1001: Credit card number, dollar amount, order number redacted
-- Ticket 1003: Email, employee ID redacted
-- Ticket 1007: Doctor name, email, dollar amount redacted
-- Ticket 1012: Email, dollar amounts redacted


/*-----------------------------------------------------------------------------
  STEP 5: COMBINED — Extract entities THEN redact for safe analytics pipeline
  Real-world pattern: extract what you need, then store a redacted version.
-----------------------------------------------------------------------------*/
CREATE OR REPLACE VIEW TICKETS_ENRICHED_SAFE AS
SELECT
    t.TICKET_ID,
    t.PRODUCT,
    t.CREATED_AT,
    -- Extracted structured data (safe to keep — it's what WE define)
    SNOWFLAKE.CORTEX.AI_EXTRACT(
        t.TICKET_TEXT,
        {
            'issue_category': 'billing, technical, access, feature_request, security, or sales',
            'urgency': 'critical, high, medium, or low',
            'dollar_impact': 'Any monetary amounts or financial impact mentioned'
        }
    ) AS EXTRACTED_FIELDS,
    -- Redacted text safe for broader access
    SNOWFLAKE.CORTEX.AI_REDACT(t.TICKET_TEXT) AS SAFE_TICKET_TEXT
FROM SUPPORT_TICKETS t;

-- Query the safe view
SELECT
    TICKET_ID,
    PRODUCT,
    EXTRACTED_FIELDS:response:issue_category::STRING AS ISSUE_CATEGORY,
    EXTRACTED_FIELDS:response:urgency::STRING AS URGENCY,
    EXTRACTED_FIELDS:response:dollar_impact::STRING AS DOLLAR_IMPACT,
    SAFE_TICKET_TEXT
FROM TICKETS_ENRICHED_SAFE
ORDER BY TICKET_ID;

-- KEY INSIGHT: This pattern enables:
-- 1. Data teams get structured analytics data from unstructured text
-- 2. Compliance teams get PII-free text for audit and sharing
-- 3. ML teams get clean training data without privacy concerns
-- All without writing a single regex or training a custom NER model.
