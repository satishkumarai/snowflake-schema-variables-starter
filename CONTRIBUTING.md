# Contributing

Thanks for helping make this starter better. Small fixes are as welcome as new examples.

## Ways to help

* **Found something that behaves differently on your account?** Open a [bug report](.github/ISSUE_TEMPLATE/bug_report.md). Include the statement, the error text, and the date. Schema variables are new, and behavior may change between releases.
* **Have an idea for an example?** Open a [feature request](.github/ISSUE_TEMPLATE/feature_request.md) first, so we can agree on scope before you write it.
* **Unclear wording?** Docs PRs are always welcome.

## Making a change

1. Fork the repo and create a branch: `git checkout -b fix/short-description`.
2. Make your change and follow the style rules below.
3. Run the checker: `python scripts/check_sql.py`.
4. Run any SQL you changed, top to bottom, in a Snowsight worksheet, and confirm every `-- expected` comment still holds.
5. Open a pull request and fill in the template.

All submissions go through review on the pull request.

## SQL style

* **One idea per file**, numbered in the order a reader should run them (`01_`, `02_`, ...).
* Every file starts with the **Apache 2.0 header** and a short block: `What it does` and `You should see`.
* **Always use full names:** `SV_STARTER_DB.CTRL.NAME` for objects and `$SV_STARTER_DB.CTRL.NAME` for variables.
* **Idempotent:** `CREATE ... IF NOT EXISTS`. Use `CREATE OR REPLACE` only for views and tasks, **never for variables**.
* Keywords in UPPER CASE, 2-space indentation, and a short comment before each step.
* Put the expected result in a comment next to the query, for example `-- 2 rows`.
* Follow [docs/naming.md](docs/naming.md) for variable names.

## Code of conduct

This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md). By taking part you agree to uphold it.
