/*=============================================================================
  USE CASE 3: CROSS-LINGUAL SUMMARIZATION & TREND INSIGHTS
  
  Enterprise Value: Aggregate insights from multilingual customer reviews
  into actionable English summaries. Surface trends across thousands of
  reviews without context window limitations.
  
  Functions demonstrated:
    - AI_TRANSLATE:      Translate reviews to a common language
    - AI_SUMMARIZE_AGG:  Aggregate summarization across multiple rows
    - AI_AGG:            Aggregate insights with custom prompts
=============================================================================*/

USE WAREHOUSE CORTEX_DEMO_WH;
USE SCHEMA CORTEX_AISQL_DEMO.ENTERPRISE;

/*-----------------------------------------------------------------------------
  STEP 1: AI_TRANSLATE — Translate non-English reviews to English
  Supports 10+ languages automatically.
-----------------------------------------------------------------------------*/
SELECT
    REVIEW_ID,
    PRODUCT_NAME,
    LANGUAGE,
    REVIEW_TEXT AS ORIGINAL_TEXT,
    CASE
        WHEN LANGUAGE = 'EN' THEN REVIEW_TEXT
        ELSE SNOWFLAKE.CORTEX.AI_TRANSLATE(REVIEW_TEXT, LANGUAGE, 'EN')
    END AS ENGLISH_TEXT
FROM PRODUCT_REVIEWS
WHERE LANGUAGE != 'EN'
ORDER BY REVIEW_ID;

-- Observation: Spanish, French, German, and Japanese reviews are all
-- accurately translated while preserving technical terminology and context.


/*-----------------------------------------------------------------------------
  STEP 2: AI_SUMMARIZE_AGG — Summarize all reviews per product
  Aggregates across multiple rows — no context window limitation.
  This is the key differentiator vs. regular LLM summarization.
  Note: AI_SUMMARIZE_AGG and AI_AGG are called without SNOWFLAKE.CORTEX. prefix.
-----------------------------------------------------------------------------*/
SELECT
    PRODUCT_NAME,
    COUNT(*) AS REVIEW_COUNT,
    ROUND(AVG(RATING), 1) AS AVG_RATING,
    AI_SUMMARIZE_AGG(
        CASE
            WHEN LANGUAGE = 'EN' THEN REVIEW_TEXT
            ELSE SNOWFLAKE.CORTEX.AI_TRANSLATE(REVIEW_TEXT, LANGUAGE, 'EN')
        END
    ) AS PRODUCT_SUMMARY
FROM PRODUCT_REVIEWS
GROUP BY PRODUCT_NAME
ORDER BY PRODUCT_NAME;

-- Observation: Each product gets a coherent summary synthesized from ALL
-- its reviews regardless of original language. The summary captures
-- both praise and criticism proportionally.


/*-----------------------------------------------------------------------------
  STEP 3: AI_AGG — Custom aggregation with specific prompts
  Unlike AI_SUMMARIZE_AGG, you control exactly what insights to extract.
-----------------------------------------------------------------------------*/

-- What are the top customer complaints per product?
SELECT
    PRODUCT_NAME,
    AI_AGG(
        CASE
            WHEN LANGUAGE = 'EN' THEN REVIEW_TEXT
            ELSE SNOWFLAKE.CORTEX.AI_TRANSLATE(REVIEW_TEXT, LANGUAGE, 'EN')
        END,
        'List the top 3 customer complaints or pain points. Be specific and include any metrics mentioned.'
    ) AS TOP_COMPLAINTS
FROM PRODUCT_REVIEWS
WHERE RATING <= 3
GROUP BY PRODUCT_NAME
ORDER BY PRODUCT_NAME;


-- What competitive advantages does each product have?
SELECT
    PRODUCT_NAME,
    AI_AGG(
        CASE
            WHEN LANGUAGE = 'EN' THEN REVIEW_TEXT
            ELSE SNOWFLAKE.CORTEX.AI_TRANSLATE(REVIEW_TEXT, LANGUAGE, 'EN')
        END,
        'What are the strongest competitive advantages mentioned by customers? Include specific numbers or metrics where available.'
    ) AS COMPETITIVE_STRENGTHS
FROM PRODUCT_REVIEWS
WHERE RATING >= 4
GROUP BY PRODUCT_NAME
ORDER BY PRODUCT_NAME;


/*-----------------------------------------------------------------------------
  STEP 4: AI_AGG — Cross-product trend analysis
  Analyze trends across the entire review corpus.
-----------------------------------------------------------------------------*/
SELECT
    AI_AGG(
        CASE
            WHEN LANGUAGE = 'EN' THEN REVIEW_TEXT
            ELSE SNOWFLAKE.CORTEX.AI_TRANSLATE(REVIEW_TEXT, LANGUAGE, 'EN')
        END,
        'Identify the 3 most important trends across all product reviews. For each trend, note which products it affects and whether it is improving or worsening. Format as a numbered list.'
    ) AS CROSS_PRODUCT_TRENDS
FROM PRODUCT_REVIEWS;


/*-----------------------------------------------------------------------------
  STEP 5: Market-specific insights — Regional analysis
  Combine translation + aggregation for regional market intelligence.
-----------------------------------------------------------------------------*/
SELECT
    LANGUAGE AS MARKET,
    COUNT(*) AS REVIEWS,
    ROUND(AVG(RATING), 1) AS AVG_RATING,
    AI_AGG(
        REVIEW_TEXT,
        'What are the unique concerns or preferences of customers in this language market? What localisation issues are mentioned?'
    ) AS MARKET_INSIGHTS
FROM PRODUCT_REVIEWS
GROUP BY LANGUAGE
HAVING COUNT(*) >= 2
ORDER BY MARKET;

-- KEY INSIGHT: Traditional approaches require:
-- 1. Hiring translators or building translation pipelines
-- 2. Training summarization models
-- 3. Building custom aggregation logic
-- 4. Dealing with context window limits for large corpora
--
-- With AI_TRANSLATE + AI_SUMMARIZE_AGG + AI_AGG, all of this is done
-- in pure SQL with no infrastructure, no training, and no token limits.
