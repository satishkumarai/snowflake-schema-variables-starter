# Naming

Good names let anyone tell what a setting does, and who should change it, without opening the code.

## Where they live

Put all schema variables in **one schema named `CTRL`**, and nothing else in it. Then this shows your whole settings panel:

```sql
SHOW SCHEMA VARIABLES IN SCHEMA SV_STARTER_DB.CTRL;
```

## Prefix = purpose

| Prefix | Meaning | Who changes it | Example |
|---|---|---|---|
| `FLAG_` | On/off switch (BOOLEAN) | On-call / operators | `FLAG_PIPELINE_ENABLED` |
| `CFG_` | Value you tune | Owners, through change control | `CFG_FRAUD_THRESHOLD_USD` |
| `STATE_` | Written by the pipeline itself | The pipeline role only | `STATE_LAST_RUN_STATUS` |
| `ENV_` | Environment label | Deploy scripts only | `ENV_NAME` |

## Units in the name

Numbers get a unit suffix: `_USD`, `_SEC`, `_ROWS`, `_PCT`.

* Bad: `CFG_FRAUD_THRESHOLD`. Dollars? Cents? A score?
* Good: `CFG_FRAUD_THRESHOLD_USD`

## Always use the full name

Write `$DATABASE.SCHEMA.NAME` everywhere, for example `$SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED`. The short form `$FLAG_PIPELINE_ENABLED` checks the user's *session* first, so anyone can override it ([pitfall 1](pitfalls.md#1-the-short-name-can-be-overridden)). `scripts/check_sql.py` enforces this.

## Comments

Every variable gets a `COMMENT` that says what happens when it changes:

```sql
CREATE VARIABLE IF NOT EXISTS SV_STARTER_DB.CTRL.FLAG_PIPELINE_ENABLED BOOLEAN DEFAULT TRUE
  COMMENT = 'On/off switch for the pipeline task';
```
