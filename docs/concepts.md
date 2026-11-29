# Concepts

## What is a schema variable?

A **named, typed value stored in a Snowflake schema**. Think of it as a setting that lives in the database:

```sql
CREATE VARIABLE IF NOT EXISTS SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD NUMBER(12,2) DEFAULT 2500;
SELECT $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD;      -- read
SET    SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 3000; -- change
```

| | Session variable (`SET x = 1`) | Schema variable |
|---|---|---|
| Lives | In your session only | In a schema |
| After you log out | Gone | Still there |
| Who sees it | Only you | Anyone you grant `USAGE` to |
| Has a type | No | Yes (BOOLEAN, NUMBER, VARCHAR, ...) |
| Permissions | None | `USAGE` (read), `MODIFY` (change) |

## How the starter uses them

```mermaid
flowchart LR
  A[New orders] --> B[(APP.ORDERS_RAW)] --> C[ORDERS_RAW_STREAM]
  C --> D{TSK_SCORE_ORDERS<br/>FLAG_PIPELINE_ENABLED?}
  D -- TRUE --> E[(APP.ORDERS_SCORED<br/>flag if amount > CFG_FRAUD_THRESHOLD_USD)]
  D -- FALSE --> F[SKIPPED<br/>orders keep waiting]
  V[[CTRL schema<br/>FLAG_PIPELINE_ENABLED<br/>CFG_FRAUD_THRESHOLD_USD]] -.-> D
  V -.-> E
  V -.-> W[V_BIG_ORDERS view]
```

* The **task** checks the switch in its `WHEN` clause. When it's off, the run is skipped and the stream keeps the orders.
* The **view** filters by the threshold at query time. Change the variable and the results change; the view itself doesn't.
* Each scored row stores `threshold_used`, so you can always tell which rule flagged it, even after the setting changes.

## Where variables work

Verified in testing: plain queries, views and secure views, masking policies, a task's `WHEN` clause and body, alerts, and caller's-rights stored procedures.

They **don't** work in owner's-rights stored procedures. Avoid them in dynamic tables; see [pitfalls](pitfalls.md).
