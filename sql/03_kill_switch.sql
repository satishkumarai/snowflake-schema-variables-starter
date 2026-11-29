-- Copyright 2026 Snowflake Chronicles
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--     https://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.

-- 03_kill_switch.sql
-- What it does : a task that processes orders only while FLAG_PIPELINE_ENABLED is TRUE.
-- You should see: switch OFF -> SKIPPED, 0 processed, 5 waiting.
--                 switch ON  -> SUCCEEDED, 5 rows scored, 2 flagged at 2500.

-- 0. One-time prerequisite (needs ACCOUNTADMIN, or ask your admin).
--    The task runs as its owner (SYSADMIN), which needs a warehouse and the
--    right to run tasks. Skip this step if SYSADMIN already has both.
USE ROLE ACCOUNTADMIN;
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE SYSADMIN;   -- change COMPUTE_WH to your warehouse
GRANT EXECUTE TASK ON ACCOUNT TO ROLE SYSADMIN;

USE ROLE SYSADMIN;
USE WAREHOUSE COMPUTE_WH;

-- 1. The task. WHEN decides whether a run happens at all:
--    there must be new orders AND the switch must be on.
CREATE OR REPLACE TASK SV_STARTER_DB.APP.TSK_SCORE_ORDERS
  WAREHOUSE = COMPUTE_WH
  SCHEDULE  = '1 MINUTE'
WHEN SYSTEM$STREAM_HAS_DATA('SV_STARTER_DB.APP.ORDERS_RAW_STREAM')
 AND $SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED
AS
INSERT INTO SV_STARTER_DB.APP.ORDERS_SCORED
SELECT order_id,
       amount_usd,
       amount_usd > $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD,
       $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD,   -- record the threshold used on every row
       SYSDATE()
FROM SV_STARTER_DB.APP.ORDERS_RAW_STREAM;

-- 2. Turn the switch OFF, then trigger one run by hand.
SET SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED = FALSE;
EXECUTE TASK SV_STARTER_DB.APP.TSK_SCORE_ORDERS;

-- >>> Wait about 30 seconds, then run the three checks below.
SELECT state, error_message   -- SKIPPED, "Conditional expression for task evaluated to false."
FROM TABLE(SV_STARTER_DB.INFORMATION_SCHEMA.TASK_HISTORY(TASK_NAME => 'TSK_SCORE_ORDERS'))
ORDER BY scheduled_time DESC LIMIT 1;
SELECT COUNT(*) AS processed FROM SV_STARTER_DB.APP.ORDERS_SCORED;      -- 0
SELECT COUNT(*) AS waiting   FROM SV_STARTER_DB.APP.ORDERS_RAW_STREAM;  -- 5 (nothing lost)

-- 3. Turn the switch ON and run again.
SET SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED = TRUE;
EXECUTE TASK SV_STARTER_DB.APP.TSK_SCORE_ORDERS;

-- >>> Wait about 30 seconds, then run the two checks below.
SELECT state                  -- SUCCEEDED
FROM TABLE(SV_STARTER_DB.INFORMATION_SCHEMA.TASK_HISTORY(TASK_NAME => 'TSK_SCORE_ORDERS'))
ORDER BY scheduled_time DESC LIMIT 1;
SELECT * FROM SV_STARTER_DB.APP.ORDERS_SCORED ORDER BY amount_usd DESC;  -- 5 rows, 2 flagged

-- Optional: let it run every minute on its own (uses warehouse credits).
-- ALTER TASK SV_STARTER_DB.APP.TSK_SCORE_ORDERS RESUME;
