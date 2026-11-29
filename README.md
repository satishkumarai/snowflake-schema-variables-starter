# Snowflake Schema Variables Starter

[![ci](https://github.com/OWNER/snowflake-schema-variables-starter/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)
[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

Learn Snowflake **schema variables** in about 8 minutes, using plain SQL you run in a worksheet.

You'll build a tiny order pipeline with two settings stored in the database:

* **`FLAG_PIPELINE_ENABLED`**: pause or resume a task with one line of SQL
* **`CFG_FRAUD_THRESHOLD_USD`**: change which orders get flagged, without editing any code

No Python, no deployment tools, nothing to install.

## Quickstart

1. Open a **Snowsight worksheet** as a user who can use `SYSADMIN` (file 03 needs `ACCOUNTADMIN` once).
2. Run each file top to bottom, in order:

| File | What you do | You should see |
|---|---|---|
| [`sql/01_setup.sql`](sql/01_setup.sql) | Create a database, 2 tables, a stream, 5 sample orders | `waiting_orders = 5` |
| [`sql/02_variables.sql`](sql/02_variables.sql) | Create, read, change and list variables; use one in a view | 2 rows at 2000, 1 row at 5000 |
| [`sql/03_kill_switch.sql`](sql/03_kill_switch.sql) | Pause and resume a task with a variable | `SKIPPED`, then `SUCCEEDED` with 2 of 5 flagged |
| [`sql/04_grants.sql`](sql/04_grants.sql) | Let one role read and another change | Analyst read works, analyst `SET` fails |
| [`sql/99_cleanup.sql`](sql/99_cleanup.sql) | Remove everything | Done |

The warehouse is `COMPUTE_WH`; change it in `03_kill_switch.sql` if yours is different.

## The 30-second version

```sql
CREATE VARIABLE IF NOT EXISTS SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD NUMBER(12,2) DEFAULT 2500;

SELECT $SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD;        -- read
SET    SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD = 3000;  -- change (everyone sees it immediately)
SHOW SCHEMA VARIABLES IN SCHEMA SV_STARTER_DB.CTRL;        -- list

GRANT USAGE  ON SCHEMA VARIABLE SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD TO ROLE analyst;  -- read
GRANT MODIFY ON SCHEMA VARIABLE SV_STARTER_DB.CTRL.CFG_FRAUD_THRESHOLD_USD TO ROLE oncall;   -- change
```

**Golden rule:** always use the full `$DATABASE.SCHEMA.NAME`. A short `$NAME` can be overridden by any user's session ([why](docs/pitfalls.md#1-the-short-name-can-be-overridden)).

## Learn more

* [Concepts](docs/concepts.md): what a schema variable is, with a diagram
* [Naming](docs/naming.md): `FLAG_` / `CFG_` / `STATE_` prefixes and unit suffixes
* [Pitfalls](docs/pitfalls.md): 5 traps, each with a runnable demo
* [Article](article/medium_article.md): the step-by-step blog post that goes with this repo

## Checking your SQL

```bash
python scripts/check_sql.py
```

The same check runs in CI on every pull request. It needs no Snowflake connection and verifies:

* license headers
* full-name variable references
* no `CREATE OR REPLACE VARIABLE`
* no variables inside dynamic tables

## Tested on

One Snowflake account, November 2026 (schema variables GA since October 2026). Some behavior differed from the published docs: privilege names, UNDROP support, and short-name references inside views. If you see something different, please [open an issue](.github/ISSUE_TEMPLATE/bug_report.md).

## Want the production version?

This starter keeps things small on purpose. A full real-time version, with dedicated roles, an audited setter procedure, snapshot/restore, drift alerts and 13 automated tests, is available as `schema-variables-control-plane`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md). Report security issues as described in [SECURITY.md](SECURITY.md).

## License

Apache 2.0. See [LICENSE](LICENSE).
