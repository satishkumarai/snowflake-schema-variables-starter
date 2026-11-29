# Security Policy

## Reporting a vulnerability

Please **don't open a public issue** for security problems. Use GitHub's [private vulnerability reporting](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability) for this repository, or email **`<maintainer-email@example.com>`** (replace before publishing). We aim to acknowledge reports within 5 business days.

This repo contains example SQL only. Problems in Snowflake itself should be reported to Snowflake.

## Security notes for anyone using these examples

* **Always use full variable names** (`$DATABASE.SCHEMA.NAME`) in views, masking policies and tasks. In testing, a short `$NAME` could be overridden by any user's session `SET`, and a masking policy written that way unmasked every row. `scripts/check_sql.py` blocks the short form.
* **`MODIFY` is the real permission.** Anyone with `MODIFY` on a variable can change it directly, so grant it only to roles that should be allowed to make the change.
* **Don't store secrets** (passwords, keys, tokens) in schema variables. Use Snowflake secrets for those.
* The examples use `SYSADMIN` and, once, `ACCOUNTADMIN` to keep things simple. In production, use dedicated roles with least privilege.

## Supported versions

Only the latest commit on `main` is maintained.
