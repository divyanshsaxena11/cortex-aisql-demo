/*=============================================================================
  TEARDOWN — Clean up all demo objects
  Run this script when you are done with the demo.
=============================================================================*/

USE ROLE ACCOUNTADMIN;

-- Drop the entire database (removes all tables, views, agents, MCP servers)
DROP DATABASE IF EXISTS CORTEX_AISQL_DEMO;

-- Drop the demo warehouse
DROP WAREHOUSE IF EXISTS CORTEX_DEMO_WH;

-- Done! All demo objects have been removed.
