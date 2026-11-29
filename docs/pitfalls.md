# Pitfalls

Five things that surprised me when testing schema variables on a real Snowflake account (November 2026). Each one has a short demo you can run after `sql/01_setup.sql` and `sql/02_variables.sql`.

> Some of this differs from the published documentation. Run the demos on your own account before relying on it.

---

## 1. The short name can be overridden

`$NAME` without database and schema looks for a **session** variable first, and any user can create one.

```sql
USE SCHEMA SV_STARTER_DB.CTRL;
SET CFG_FRAUD_THRESHOLD_USD = 0;
SELECT $CFG_FRAUD_THRESHOLD_USD,                    -- 0    (the session wins)
       $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD;  -- 2500 (the real setting)
UNSET CFG_FRAUD_THRESHOLD_USD;
```

**Why it matters:** in testing, a masking policy written with the short name **unmasked every row** for a user who ran one `SET`.
**Fix:** always use `$DATABASE.SCHEMA.NAME`. `scripts/check_sql.py` catches the short form.

## 2. People who query a view need permission on its variables

With tables, being allowed to query a view is enough. With variables, **the person running the query** also needs `USAGE` on every variable the view reads. Without it, the query fails. Through a secure view or masking policy, the error is `Error in secure object`.

**Fix:** grant `USAGE ON SCHEMA VARIABLE ...` to every role that queries the view (see `sql/04_grants.sql`).

## 3. `SET` doesn't roll back

```sql
BEGIN;
SET SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 1;
ROLLBACK;
SELECT $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD;  -- 1: the change stayed
SET SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 2500;
```

**Why it matters:** a variable can't safely track "how far my pipeline got". If the data rolls back, the variable doesn't.
**Fix:** use streams or tables for progress, and variables for settings.

## 4. There's no undo for DROP

In testing, `UNDROP VARIABLE` returned *"UNDROP not supported for objects of type SCHEMA_VARIABLE"*. A dropped variable is gone, and so are its grants.

**Fix:** use `CREATE VARIABLE IF NOT EXISTS`, never `CREATE OR REPLACE VARIABLE` (the checker blocks it). For anything important, copy the values to a table on a schedule:

```sql
SHOW SCHEMA VARIABLES IN SCHEMA SV_STARTER_DB.CTRL
  ->> SELECT "name", "data_type", "value" FROM $1;
```

## 5. Keep variables out of dynamic tables

A dynamic table that reads a variable switches to **FULL refresh** ("change tracking is not supported on queries with variables"), so it rebuilds everything on every refresh.

**Fix:** apply the setting earlier (like the task in `03_kill_switch.sql`), save the result on the row (`threshold_used`), and keep the dynamic table variable-free.

---

## Also worth knowing

* **Last write wins.** If two sessions read, add 1 and write at the same moment, updates get lost: 29 of 40 in my test with 4 parallel writers. Fine for switches; don't use variables as counters.
* **Values are typed.** Setting a NUMBER variable to `'abc'` fails immediately.
* **`SET` takes constants only.** `SET v = (SELECT MAX(x) FROM t)` fails. Inside a stored procedure, build the value first and use `EXECUTE IMMEDIATE`.
* **Privilege names.** `USAGE` and `MODIFY` with `ON SCHEMA VARIABLE` worked. `READ` / `WRITE` were rejected.
