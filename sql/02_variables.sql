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

-- 02_variables.sql
-- What it does : create, read, change and list schema variables; use one in a view.
-- You should see: view returns 2 rows at 2000 and 1 row at 5000; the short-name demo
--                 returns 0 (your session) while the full name returns 2500.

USE ROLE SYSADMIN;

-- 1. CREATE typed settings with a starting value.
--    Use IF NOT EXISTS, never OR REPLACE: OR REPLACE resets the value, and
--    in testing UNDROP was not supported for schema variables.
CREATE VARIABLE IF NOT EXISTS SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED BOOLEAN DEFAULT TRUE
  COMMENT = 'On/off switch for the pipeline task';

CREATE VARIABLE IF NOT EXISTS SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD NUMBER(12,2) DEFAULT 2500
  COMMENT = 'Orders above this amount are flagged';

-- 2. READ: a $ in front of the full database.schema.name.
SELECT $SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED  AS pipeline_on,      -- TRUE
       $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD AS fraud_threshold;  -- 2500

-- 3. CHANGE with SET and the full name. Every reader sees it immediately.
SET SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 2000;

-- 4. LIST everything in the settings schema.
SHOW SCHEMA VARIABLES IN SCHEMA SV_STARTER_DB.CTRL;

-- 5. USE IN A VIEW: results follow the setting; the view never changes.
CREATE OR REPLACE VIEW SV_STARTER_DB.APP.V_BIG_ORDERS AS
SELECT order_id, amount_usd
FROM SV_STARTER_DB.APP.ORDERS_RAW
WHERE amount_usd > $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD;   -- always the full name

SELECT * FROM SV_STARTER_DB.APP.V_BIG_ORDERS;   -- 2 rows (2750, 9100) at 2000

SET SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 5000;
SELECT * FROM SV_STARTER_DB.APP.V_BIG_ORDERS;   -- 1 row (9100) at 5000

SET SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 2500;   -- back to the default

-- 6. WHY THE FULL NAME MATTERS: a short $NAME checks YOUR SESSION first.
USE SCHEMA SV_STARTER_DB.CTRL;
SET CFG_FRAUD_THRESHOLD_USD = 0;                              -- a session variable, this session only
SELECT $CFG_FRAUD_THRESHOLD_USD                   AS short_name, -- 0    <- your session wins  -- lint: allow-short-name
       $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD AS full_name;  -- 2500 <- the real setting
UNSET CFG_FRAUD_THRESHOLD_USD;
