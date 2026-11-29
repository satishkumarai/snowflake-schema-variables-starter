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

-- 01_setup.sql
-- What it does : creates a tiny orders pipeline (database, 2 tables, a stream, 5 orders).
-- You should see: waiting_orders = 5
-- Safe to re-run. Run files in order: 01 -> 02 -> 03 -> 04, then 99 to clean up.

USE ROLE SYSADMIN;   -- any role that can create a database

-- Two schemas: CTRL holds settings (schema variables), APP holds data.
CREATE DATABASE IF NOT EXISTS SV_STARTER_DB;
CREATE SCHEMA   IF NOT EXISTS SV_STARTER_DB.CTRL;
CREATE SCHEMA   IF NOT EXISTS SV_STARTER_DB.APP;

-- New orders land here.
CREATE TABLE IF NOT EXISTS SV_STARTER_DB.APP.ORDERS_RAW (
  order_id    VARCHAR,
  amount_usd  NUMBER(12,2),
  ordered_at  TIMESTAMP_NTZ DEFAULT SYSDATE()
);

-- Processed orders go here, with a fraud flag and the threshold that was used.
CREATE TABLE IF NOT EXISTS SV_STARTER_DB.APP.ORDERS_SCORED (
  order_id          VARCHAR,
  amount_usd        NUMBER(12,2),
  is_fraud_suspect  BOOLEAN,
  threshold_used    NUMBER(12,2),
  processed_at      TIMESTAMP_NTZ
);

-- A stream tracks which raw orders have not been processed yet.
CREATE STREAM IF NOT EXISTS SV_STARTER_DB.APP.ORDERS_RAW_STREAM
  ON TABLE SV_STARTER_DB.APP.ORDERS_RAW APPEND_ONLY = TRUE;

-- Sample orders (only inserted if the table is empty, so re-runs don't duplicate them).
INSERT INTO SV_STARTER_DB.APP.ORDERS_RAW (order_id, amount_usd)
SELECT * FROM VALUES
  ('ORD-001',  120.00),
  ('ORD-002', 2750.00),
  ('ORD-003',   45.50),
  ('ORD-004', 9100.00),
  ('ORD-005', 1999.99)
WHERE NOT EXISTS (SELECT 1 FROM SV_STARTER_DB.APP.ORDERS_RAW);

SELECT COUNT(*) AS waiting_orders FROM SV_STARTER_DB.APP.ORDERS_RAW_STREAM;
