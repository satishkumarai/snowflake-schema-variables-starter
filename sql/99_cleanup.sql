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

-- 99_cleanup.sql
-- What it does : removes everything this starter created.
-- Note: schema variables could not be UNDROPped in testing; this is permanent.

USE ROLE SYSADMIN;
DROP DATABASE IF EXISTS SV_STARTER_DB;

USE ROLE SECURITYADMIN;
DROP ROLE IF EXISTS SV_STARTER_ANALYST;
DROP ROLE IF EXISTS SV_STARTER_ONCALL;

-- Optional: undo the one-time prerequisite from 03_kill_switch.sql.
-- USE ROLE ACCOUNTADMIN;
-- REVOKE EXECUTE TASK ON ACCOUNT FROM ROLE SYSADMIN;
-- REVOKE USAGE ON WAREHOUSE COMPUTE_WH FROM ROLE SYSADMIN;
