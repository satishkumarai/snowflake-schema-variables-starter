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

-- 04_grants.sql
-- What it does : two example roles. An analyst can READ the threshold; on-call can
--                also CHANGE the switch.
-- You should see: analyst read works; analyst SET fails asking for MODIFY.
--
-- Privileges (verified on a real account, Nov 2026):
--   USAGE  ON SCHEMA VARIABLE -> read the value
--   MODIFY ON SCHEMA VARIABLE -> change the value
-- Some docs show READ / WRITE; those were rejected in testing.

USE ROLE SECURITYADMIN;
CREATE ROLE IF NOT EXISTS SV_STARTER_ANALYST;
CREATE ROLE IF NOT EXISTS SV_STARTER_ONCALL;
GRANT ROLE SV_STARTER_ANALYST TO ROLE SYSADMIN;   -- lets you switch to them below
GRANT ROLE SV_STARTER_ONCALL  TO ROLE SYSADMIN;

USE ROLE SYSADMIN;
GRANT USAGE ON DATABASE SV_STARTER_DB      TO ROLE SV_STARTER_ANALYST;
GRANT USAGE ON SCHEMA   SV_STARTER_DB.CTRL TO ROLE SV_STARTER_ANALYST;
GRANT USAGE ON DATABASE SV_STARTER_DB      TO ROLE SV_STARTER_ONCALL;
GRANT USAGE ON SCHEMA   SV_STARTER_DB.CTRL TO ROLE SV_STARTER_ONCALL;

GRANT USAGE         ON SCHEMA VARIABLE SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD TO ROLE SV_STARTER_ANALYST;
GRANT USAGE, MODIFY ON SCHEMA VARIABLE SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED   TO ROLE SV_STARTER_ONCALL;

-- Try it as the analyst. Secondary roles are turned off so only this role counts.
USE ROLE SV_STARTER_ANALYST;
USE SECONDARY ROLES NONE;
SELECT $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD AS analyst_can_read;   -- 2500 (no warehouse needed)

-- This one is EXPECTED to fail with "... must have MODIFY granted ...":
-- SET SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 1;

-- Try it as on-call.
USE ROLE SV_STARTER_ONCALL;
USE SECONDARY ROLES NONE;
SET SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED = TRUE;   -- works: on-call has MODIFY
SELECT $SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED AS oncall_can_change;  -- TRUE

USE ROLE SYSADMIN;
USE SECONDARY ROLES ALL;
